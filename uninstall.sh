#!/usr/bin/env bash
# Removes the Turkish language pack (and reverses patches if install.sh --patches was used). Chats/config untouched.
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); HOME_DIR=${HERMES_HOME:-$HOME/.hermes}
[ "${1:-}" = "--home" ] && HOME_DIR=$2
M="$HOME_DIR/locales/.hermes-agent-turkish.json"; [ -f "$M" ] || { echo "not installed"; exit 0; }
CO=$(sed -n 's/.*"checkout":"\([^"]*\)".*/\1/p' "$M")
if [ -n "$CO" ]; then for p in $(ls -r "$HERE"/patches/000*.patch); do git -C "$CO" apply --reverse --check "$p" 2>/dev/null && git -C "$CO" apply --reverse "$p" && echo "patch reversed: $(basename "$p")"; done; fi
rm -f "$HOME_DIR/locales/tr.desktop.yaml" "$M"
b=$(ls -t "$HOME_DIR"/locales/tr.desktop.yaml.bak-* 2>/dev/null | head -1 || true); [ -n "$b" ] && mv "$b" "$HOME_DIR/locales/tr.desktop.yaml" && echo "previous pack restored"
echo "removed. Restart the Hermes backend."
