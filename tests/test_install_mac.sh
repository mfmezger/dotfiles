#!/bin/bash
# Exercise the installer offline. Only the listed tools can run in the sandbox.
set -e
ROOT=$(cd "$(dirname "$0")/.." && pwd)
SANDBOX=$(mktemp -d)
trap 'rm -rf "$SANDBOX"' EXIT
BIN="$SANDBOX/bin"
mkdir -p "$BIN" "$SANDBOX/home/.oh-my-zsh"
for TOOL in dirname mkdir mktemp mv rm grep; do
    ln -s "$(command -v "$TOOL")" "$BIN/$TOOL"
done

cat > "$BIN/mock" << 'EOF'
#!/bin/bash
set -e
case "${0##*/}:$1" in
    atuin:history) [[ ! -f $HOME/populated ]] || echo '2026-01-01' ;;
    atuin:import) echo imported >> "$HOME/populated" ;;
    git:clone)
        mkdir -p "${!#}/.git"
        echo "${@: -2:1}" > "${!#}/.git/origin"
        ;;
    git:-C)
        if [[ $3 == config ]]; then
            read -r URL < "$2/.git/origin"
            echo "$URL"
        fi
        ;;
    git:config)
        if [[ $* == *user.name ]]; then
            echo Test
        elif [[ -f $HOME/populated && $SCENARIO != warning ]]; then
            echo test@example.invalid
        fi
        ;;
    uv:run) [[ $SCENARIO != warning ]] || exit 2 ;;
    brew:bundle) [[ $SCENARIO != failure ]] || exit 7 ;;
    chsh:*) exit 99 ;;
esac
EOF
chmod +x "$BIN/mock"
for TOOL in atuin git uv brew rustup cargo stow defaults killall chsh zsh; do
    ln -s mock "$BIN/$TOOL"
done

run_install() {
    env -i PATH="$BIN" HOME="$SANDBOX/home" SHELL=/bin/zsh SCENARIO="$1" \
        /bin/bash -c 'OSTYPE=darwin; source "$1"' bash "$ROOT/install_mac.sh" > "$SANDBOX/log" 2>&1 <<< "$2"
}

run_install clean y
grep -q '9 OK.*1 skipped.*0 warnings' "$SANDBOX/log"
grep -q 'Already using zsh' "$SANDBOX/log"
if grep -Eq '>>>|Missing Git|/etc/shells' "$SANDBOX/log"; then exit 1; fi

run_install warning ny
grep -q 'Full + personal' "$SANDBOX/log"
grep -q '✓ Keeping existing checkout:' "$SANDBOX/log"
grep -q 'Atuin history already populated' "$SANDBOX/log"
grep -q 'Finder sort could not be fully verified' "$SANDBOX/log"
grep -q '9 OK.*0 skipped.*1 warning' "$SANDBOX/log"
grep -q 'Missing Git email' "$SANDBOX/log"
if grep -q 'Missing Git name' "$SANDBOX/log"; then exit 1; fi
[[ $(wc -l < "$SANDBOX/home/populated") -eq 1 ]]

STATUS=0
run_install failure y || STATUS=$?
[[ $STATUS == 7 ]]
if grep -q 'Installation complete' "$SANDBOX/log"; then exit 1; fi
