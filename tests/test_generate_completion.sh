#!/bin/bash
# Run offline with: bash tests/test_generate_completion.sh
set -e
source "$(dirname "$0")/../scripts/common.sh"

SANDBOX=$(mktemp -d)
trap 'rm -rf "$SANDBOX"' EXIT
export HOME="$SANDBOX/test home"
DIR="$HOME/.local/share/zsh/completions"

partial_output() {
    echo 'incomplete output'
    return 1
}

generate_completion _example printf '%s\n' 'good output'
grep -Fxq 'good output' "$DIR/_example"
generate_completion _example partial_output 2> "$SANDBOX/warning"
grep -Fq 'Warning' "$SANDBOX/warning"
grep -Fxq 'good output' "$DIR/_example"
generate_completion _example missing-tool-for-completion-test
grep -Fxq 'good output' "$DIR/_example"
generate_completion _new partial_output 2> /dev/null
test ! -e "$DIR/_new"
test -z "$(find "$DIR" -name '.*.??????' -print)"
generate_completion _example printf '%s\n' 'updated output'
grep -Fxq 'updated output' "$DIR/_example"
