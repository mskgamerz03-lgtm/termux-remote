#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail
if [[ -z "${PREFIX:-}" ]]; then echo "Run inside Termux."; exit 1; fi
pkg install -y git openssh openssl coreutils
DEST="$HOME/termux-remote"
REPO_URL="https://github.com/mskgamerz03-lgtm/termux-remote.git"
if [[ -d "$DEST/.git" ]]; then
  echo "Updating TERMUX-REMOTE..."
  git -C "$DEST" pull --ff-only
else
  echo "Installing TERMUX-REMOTE..."
  git clone "$REPO_URL" "$DEST"
fi
chmod 700 "$DEST"/*.sh
cat > "$PREFIX/bin/termux-remote" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
exec bash "$DEST/remote.sh" "\$@"
EOF
cat > "$PREFIX/bin/termux-controller" <<EOF
#!/data/data/com.termux/files/usr/bin/bash
exec bash "$DEST/controller.sh" "\$@"
EOF
chmod 700 "$PREFIX/bin/termux-remote" "$PREFIX/bin/termux-controller"
printf '\nTERMUX-REMOTE installed at %s\n' "$DEST"
echo "Remote owner: termux-remote"
echo "Controller:   termux-controller --token \"<token>\""
