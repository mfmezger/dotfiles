#!/bin/bash
set -e

PAM_DIR=/etc/pam.d
if [[ "$OSTYPE" != darwin* || ! -f "$PAM_DIR/sudo_local.template" ]]; then
    echo "This command requires macOS Sonoma or newer." >&2
    exit 1
fi

LOCAL_CONFIG="$PAM_DIR/sudo_local"
if [[ -e "$LOCAL_CONFIG" || -L "$LOCAL_CONFIG" ]]; then
    if grep -Eq '^auth[[:space:]]+sufficient[[:space:]]+pam_tid\.so([[:space:]]|$)' "$LOCAL_CONFIG"; then
        echo "Touch ID is already configured for sudo."
        exit 0
    fi
    echo "Leaving existing $LOCAL_CONFIG unchanged. To enable Touch ID, review it with sudoedit and uncomment or add: auth sufficient pam_tid.so" >&2
    exit 1
fi

# Create a root-owned local override; never overwrite another configuration.
sudo /bin/bash -c 'set -C; umask 022; printf "%s\n" "auth sufficient pam_tid.so" > "$1"' -- "$LOCAL_CONFIG"
echo "Touch ID enabled. Run sudo -k && sudo -v to try it."
