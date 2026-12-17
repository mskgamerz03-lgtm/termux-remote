#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail
BASE="$HOME/.termux-remote"
if [[ -f "$BASE/session.pid" ]]; then
  PID="$(cat "$BASE/session.pid" 2>/dev/null || true)"
  if [[ "$PID" =~ ^[0-9]+$ ]]; then kill "$PID" 2>/dev/null || true; fi
fi
rm -rf "$BASE"
rm -rf "$HOME/.termux_remote_controller."*
rm -f "$PREFIX/bin/termux-remote" "$PREFIX/bin/termux-controller"
echo "TERMUX-REMOTE temporary session data removed. Repository files were left untouched."
