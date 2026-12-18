#!/usr/bin/env bash
# Hermes Agent Turkish Language Pack 1.0.6 - language pack installer for Linux/macOS (Hermes Agent v1.0.6).
# Copies pack/tr.desktop.yaml into $HERMES_HOME/locales. Never touches chats, memory, config, keys.
#   ./install.sh [--home DIR] [--patches CHECKOUT_DIR]   (--patches also applies the Desktop source patches)
set -euo pipefail
HERE=$(cd "$(dirname "$0")" && pwd); HOME_DIR=${HERMES_HOME:-$HOME/.hermes}; CO=""
while [ $# -gt 0 ]; do case $1 in --home) HOME_DIR=$2; shift 2;; --patches) CO=$2; shift 2;; *) echo "unknown option $1"; exit 2;; esac; done
mkdir -p "$HOME_DIR/locales"; T="$HOME_DIR/locales/tr.desktop.yaml"; M="$HOME_DIR/locales/.hermes-agent-turkish.json"
[ -f "$T" ] && [ ! -f "$M" ] && cp "$T" "$T.bak-$(date +%Y%m%d%H%M%S)"
applied=""
if [ -n "$CO" ]; then
  tag=$(git -C "$CO" describe --tags --always); [ "$tag" = v1.0.6 ] || { echo "package is for v1.0.6, found $tag"; exit 1; }
  for p in "$HERE"/patches/000*.patch; do
    if git -C "$CO" apply --reverse --check "$p" 2>/dev/null; then echo "patch already applied: $(basename "$p")"; continue; fi
    git -C "$CO" apply --check "$p" || { echo "patch does not apply: $(basename "$p")"; exit 1; }
  done
  for p in "$HERE"/patches/000*.patch; do
    git -C "$CO" apply --reverse --check "$p" 2>/dev/null && continue
    git -C "$CO" apply "$p"; applied="$applied \"$(basename "$p")\""; echo "patch applied: $(basename "$p")"
  done
fi
install -m 644 "$HERE/pack/tr.desktop.yaml" "$T"
printf '{"version":"1.0.6","hermes":"v1.0.6","checkout":"%s","patches":[%s]}\n' "$CO" "$(echo $applied | sed 's/" "/","/g')" > "$M"
echo "installed $T. Restart the Hermes backend, then choose Turkish in Settings > Appearance > Language."
