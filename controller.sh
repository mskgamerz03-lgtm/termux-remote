#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

REPO_VERSION="1.1.0"

print_banner() {
  printf '\033[1;36m'
  cat <<'EOF'
  ╔══════════════════════════════════════╗
  ║          TERMUX REMOTE               ║
  ║             Controller               ║
  ╚══════════════════════════════════════╝
EOF
  printf '\033[0m'
}

usage() {
  cat <<EOF
Usage: bash controller.sh [options]

Options:
  -t, --token TOKEN  Connect using a shared session token
  -h, --help         Show this help
EOF
}

TOKEN=""
while [[ $# -gt 0 ]]; do
  case "$1" in
    -t|--token)
      [[ $# -ge 2 ]] || { echo "Missing token after $1."; exit 2; }
      TOKEN="$2"; shift 2 ;;
    -h|--help)
      print_banner; usage; exit 0 ;;
    *)
      echo "Unknown option: $1"; usage; exit 2 ;;
  esac
done

if [[ -z "${PREFIX:-}" || ! -x "$PREFIX/bin/ssh" ]]; then
  echo "ERROR: Open this script inside Termux."; exit 1
fi
pkg install -y openssh coreutils
print_banner
printf '\033[1mTERMUX-REMOTE v%s — CONTROLLER\033[0m\n\n' "$REPO_VERSION"
if [[ -z "$TOKEN" ]]; then
  echo "Paste the one-time token shared by the owner of the remote device."
  read -r -p "Connection token: " TOKEN
fi
[[ -n "$TOKEN" ]] || { echo "No token entered."; exit 1; }
PAYLOAD="$(printf '%s' "$TOKEN" | base64 -d 2>/dev/null)" || { echo "Invalid token encoding."; exit 1; }
IFS='|' read -r VERSION HOST PORT USER_NAME HOST_FP KEY_B64 EXTRA <<< "$PAYLOAD"
if [[ "$VERSION" != "TRM1" || ! "$HOST" =~ ^[A-Za-z0-9.-]+$ || ! "$PORT" =~ ^[0-9]+$ || ! "$USER_NAME" =~ ^[A-Za-z0-9._-]+$ || ! "$HOST_FP" =~ ^SHA256:[A-Za-z0-9+/=]+$ || -z "$KEY_B64" || -n "${EXTRA:-}" ]]; then
  echo "Invalid or unsupported token."; exit 1
fi
(( PORT >= 1 && PORT <= 65535 )) || { echo "Invalid port."; exit 1; }
TMP="$(mktemp -d "$HOME/.termux_remote_controller.XXXXXX")"
chmod 700 "$TMP"
cleanup() { rm -rf "$TMP"; echo; echo "Controller session ended; temporary local key removed."; }
trap cleanup EXIT
KEYFILE="$TMP/client_key"
KNOWN="$TMP/known_hosts"
printf '%s' "$KEY_B64" | base64 -d > "$KEYFILE" || { echo "Invalid private key data."; exit 1; }
chmod 600 "$KEYFILE"
echo "Checking remote SSH host identity..."
ssh-keyscan -T 10 -p "$PORT" "$HOST" 2>/dev/null > "$KNOWN"
[[ -s "$KNOWN" ]] || { echo "Could not obtain SSH host key. Connection cancelled."; exit 1; }
ACTUAL_FP="$(ssh-keygen -lf "$KNOWN" 2>/dev/null | awk 'NR==1 {print $2}')"
if [[ "$ACTUAL_FP" != "$HOST_FP" ]]; then
  echo "SECURITY ERROR: SSH host fingerprint mismatch. Do not connect."; exit 1
fi
echo "Host identity verified. Connecting to the owner's temporary Termux shell..."
echo "Use Ctrl+D to exit. The owner can also stop the session with Ctrl+C."
ssh -tt -i "$KEYFILE" -p "$PORT" \
  -o IdentitiesOnly=yes \
  -o UserKnownHostsFile="$KNOWN" \
  -o StrictHostKeyChecking=yes \
  -o ServerAliveInterval=30 \
  -o ServerAliveCountMax=3 \
  "$USER_NAME@$HOST"
