import fcntl
import os
from pathlib import Path
import pty
import struct
import subprocess
import sys
import tempfile
import termios
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / 'scripts'))
import brew_dashboard as ui


class DashboardTest(unittest.TestCase):
    def setUp(self):
        self.dashboard = ui.Dashboard()

    def row(self, size, seconds, total='100.0MB', width=100):
        line = f'\033[34m⠋\033[0m Cask draw.io  ###        Downloading {size}/{total}'
        return ui.SGR.sub('', self.dashboard.render(line, width, seconds))

    def test_progress_speed_and_retry(self):
        self.row(' 20.0MB', 0)
        line = self.row(' 40.0MB', 2)
        for field in ('draw.io', '40%', '10.0 MB/s', 'ETA 00:06', '◷ 00:02'):
            self.assertIn(field, line)
        self.assertIn('idle 00:15', self.row(' 40.0MB', 17))
        self.assertNotIn('idle', self.row('  1.0MB', 18))

    def test_unknown_total_and_plain_output(self):
        line = self.row(' 32.0KB', 0, '-------')
        self.assertIn('LIVE', line)
        self.assertNotIn('%', line)
        self.assertNotIn('ETA', line)
        self.assertIn('Downloading', self.row(' 40.0KB', 1, width=30))
        for width in range(38, 130):
            self.assertLessEqual(len(self.row(' 42.0MB', 2, width=width)), width)

    def test_terminal_forwards_arguments_diagnostics_and_exit_code(self):
        with tempfile.TemporaryDirectory() as folder:
            brew = Path(folder) / 'brew'
            brew.write_text(r'''#!/bin/bash
set -e
[[ -t 1 && $1 == bundle && $2 == --verbose && $3 == '--file=a b' ]] || exit 99
printf '\r⠋ Cask demo   ###   Downloading   2.0MB/  4.0MB\033[K\n'
printf 'normal output\n'
printf 'diagnostic\n' >&2
exit 7
''')
            brew.chmod(0o700)
            master, slave = pty.openpty()
            try:
                fcntl.ioctl(slave, termios.TIOCSWINSZ, struct.pack('HHHH', 24, 90, 0, 0))
                result = subprocess.run(
                    [sys.executable, '-I', ui.__file__, '--file=a b'], stdout=slave,
                    stderr=subprocess.PIPE, env=dict(os.environ, PATH=folder), timeout=5,
                )
                self.assertEqual(result.returncode, 7, result.stderr)
                self.assertEqual(result.stderr, b'diagnostic\n')
                output = os.read(master, 4096)
                self.assertIn(b'50%', output)
                self.assertIn(b'normal output', output)
            finally:
                os.close(master)
                os.close(slave)


if __name__ == '__main__':
    unittest.main()
