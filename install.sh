#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail
if [[ -z "${PREFIX:-}" ]]; then echo "Run inside Termux."; exit 1; fi
pkg install -y git openssh openssl coreutils
DEST="$HOME/termux-remote"
if [[ -d "$DEST/.git" ]]; then
  git -C "$DEST" pull --ff-only
else
  echo "Set the repository URL in this installer before publishing, or clone it directly."
  exit 1
fi
chmod 700 "$DEST"/*.sh
printf '\nInstalled at %s\n' "$DEST"
echo "Friend: bash ~/termux-remote/remote.sh"
echo "Controller: bash ~/termux-remote/controller.sh"
