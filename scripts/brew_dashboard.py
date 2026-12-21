#!/usr/bin/env python3
"""Decorate Homebrew's live download rows, leaving prompts and errors alone."""

import errno
import fcntl
import os
import pty
import re
import signal
import subprocess
import sys
import termios
import time
from collections import deque


def rgb(code):
    return '\033[38;2;%d;%d;%dm' % tuple(bytes.fromhex(code))


CYAN, BLUE, PURPLE, GOLD, GREEN, MUTED, RED = map(
    rgb, '00B7C9 6796E6 D27CED FFC44C 9ED54E 8893A1 FF3333'.split()
)
RESET = '\033[0m'
# Homebrew DownloadQueue redraws one row per transfer, ending it with erase-to-EOL.
ROW = re.compile(rb'\r([^\r\n]*?Downloading +[^\r\n]*?)\x1b\[K')
SGR = re.compile(r'\x1b\[[0-9;]*m')
SIZE = r'\d+(?:\.\d+)? *[KMG]?B'
TRANSFER = re.compile(rf'\S+ +(.+?) +#* *Downloading +({SIZE})/ *({SIZE}|-+)')


def size_bytes(value):
    number, unit = re.fullmatch(r'([\d.]+) *([KMG]?B)', value).groups()
    return float(number) * 1000 ** ('B', 'KB', 'MB', 'GB').index(unit)


def clock(seconds):
    return '%02d:%02d' % divmod(int(seconds), 60)


class Dashboard:
    def __init__(self):
        self.history = {}
        self.started = {}

    def render(self, line, width, now):
        match = TRANSFER.fullmatch(SGR.sub('', line))
        if not match or width < 38:
            return line
        name, fetched, total = match.groups()
        if '✘' in line or '✔' in line or not name.isascii() or not name.isprintable():
            return line
        done = size_bytes(fetched)
        goal = 0 if total.startswith('-') else size_bytes(total)
        samples = self.history.setdefault(name, deque())
        if samples and done < samples[-1][1]:
            samples.clear()  # retry
        if not samples:
            self.started[name] = now
        if not samples or done != samples[-1][1]:
            samples.append((now, done))
        while len(samples) > 1 and now - samples[1][0] > 5:
            samples.popleft()
        elapsed = now - samples[0][0]
        rate = (done - samples[0][1]) / elapsed if elapsed else 0
        idle = now - samples[-1][0]
        if idle >= 15:
            metrics = f'{RED}idle {clock(idle)}'
        elif rate > 0:
            speed = f'{rate/1e6:.1f} MB/s' if rate >= 1e6 else f'{rate/1e3:.1f} KB/s'
            metrics = GREEN + speed
            if goal > done and width >= 70:
                metrics += f'  {PURPLE}ETA {clock((goal-done)/rate)}'
        else:
            metrics = MUTED + '…'

        size = fetched.strip() + ('/' + total.strip() if goal and width >= 60 else '')
        percent = f'{min(100, int(100 * done / goal)):3d}%' if goal else 'LIVE'
        # Reserve the same columns across concurrent downloads, including unknown totals.
        metric_width = 22 if width >= 70 else 11
        metrics += ' ' * (metric_width - len(SGR.sub('', metrics)))
        size_width = 15 if width >= 60 else 7
        stats = f'{GOLD}{percent}  {BLUE}{size:<{size_width}}  {metrics}'
        if width >= 90:
            stats += f'  {MUTED}◷ {clock(now - self.started[name])}'
        room = width - len(SGR.sub('', stats)) - 7
        if room < 16:
            short = name.split(' ', 1)[-1][:width - 17]
            return f'{CYAN}↓ {short}  {GOLD}{percent}  {BLUE}{fetched.strip()}{RESET}'
        label_width = min(28, max(11, room // 2))
        label = name[:label_width].ljust(label_width)
        count = min(40, room - len(label))
        if goal:
            filled = min(count, int(count * done / goal))
            bar = GOLD + '━' * filled + '┄' * (count - filled)
        else:
            pos = int(now * 6) % count
            bar = GOLD + '┄' * pos + '◆' + '┄' * (count - pos - 1)
        return f'{CYAN}↓ {label}  {bar}  {stats}{RESET}'


def run_bundle(args):
    # Only stdout gets a pseudo-terminal: brew still owns stdin and stderr.
    command = ['brew', 'bundle', '--verbose', *args]
    try:
        master, slave = pty.openpty()
        attrs = termios.tcgetattr(slave)
        attrs[1] &= ~termios.OPOST  # avoid translating newlines twice
        termios.tcsetattr(slave, termios.TCSANOW, attrs)

        def resize(*_):
            size = fcntl.ioctl(1, termios.TIOCGWINSZ, bytes(8))
            fcntl.ioctl(master, termios.TIOCSWINSZ, size)

        resize()
    except OSError:
        os.execvp('brew', command)
    signal.signal(signal.SIGWINCH, resize)
    dashboard = Dashboard()
    started = time.monotonic()
    print(f'{CYAN}◆  MAYU  {MUTED}│  {GOLD}Homebrew  {PURPLE}·  {os.path.basename(args[0])}{RESET}', flush=True)
    child = subprocess.Popen(command, stdout=slave)
    os.close(slave)
    signal.signal(signal.SIGTERM, lambda *_: child.terminate())
    try:
        while True:
            try:
                data = os.read(master, 65536)
            except OSError as error:
                if error.errno == errno.EIO:  # Linux PTY EOF
                    break
                raise
            if not data:
                break
            width = os.get_terminal_size().columns
            now = time.monotonic()

            def decorate(match):
                line = match[1].decode('utf-8', 'surrogateescape')
                text = dashboard.render(line, width, now)
                return b'\r' + text.encode('utf-8', 'surrogateescape') + b'\033[K'

            sys.stdout.buffer.write(ROW.sub(decorate, data))
            sys.stdout.buffer.flush()
    except KeyboardInterrupt:
        child.send_signal(signal.SIGINT)
    finally:
        signal.signal(signal.SIGWINCH, signal.SIG_DFL)
        os.close(master)
    status = child.wait()
    print(f'\033[?7h\033[?25h{MUTED}  ◷ Homebrew  {clock(time.monotonic() - started)}{RESET}')
    return status if status >= 0 else 128 - status


def preview():
    import shutil

    dashboard = Dashboard()
    print(f'{CYAN}◆  MAYU  {MUTED}│  Homebrew  ·  simulated downloads{RESET}')
    try:
        for tick in range(41):
            width = shutil.get_terminal_size().columns
            if tick:
                print('\033[3A', end='')
            rows = [
                f'⠹ Cask draw.io  ###   Downloading {tick * 3.7:5.1f}MB/148.0MB',
                f'⠹ Bottle typst      Downloading {tick * 80:5.1f}KB/-------',
                '⠹ Cask demo  ##   Downloading   3.0MB/ 16.0MB',
            ]
            for row in rows:
                print('\033[K' + dashboard.render(row, width, tick / 2))
            sys.stdout.flush()
            time.sleep(0.1)
    finally:
        print(RESET)


if __name__ == '__main__':
    if sys.argv[1:] == ['--preview']:
        preview()
    elif len(sys.argv) == 2 and sys.argv[1].startswith('--file='):
        sys.exit(run_bundle(sys.argv[1:]))
    else:
        sys.exit('Use --preview or --file=PATH')
