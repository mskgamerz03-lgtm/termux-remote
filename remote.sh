#!/data/data/com.termux/files/usr/bin/bash
set -Eeuo pipefail

# TERMUX-REMOTE: friend-side session launcher. Runs only while this script is open.
REPO_VERSION="1.0.0"
if [[ -z "${PREFIX:-}" || ! -x "$PREFIX/bin/sshd" ]]; then
  echo "ERROR: Open this script inside Termux."
  exit 1
fi

pkg install -y openssh openssl coreutils grep sed
BASE="$HOME/.termux-remote"
mkdir -p "$BASE"
chmod 700 "$BASE"
if [[ -f "$BASE/session.pid" ]] && kill -0 "$(cat "$BASE/session.pid" 2>/dev/null)" 2>/dev/null; then
  echo "A TERMUX-REMOTE session is already running. Stop it first."
  exit 1
fi

TMP="$(mktemp -d "$BASE/session.XXXXXX")"
chmod 700 "$TMP"
AUTHFILE="$TMP/authorized_keys"
HOSTKEY="$TMP/ssh_host_ed25519_key"
WRAPPER="$TMP/remote-shell"
LOG="$TMP/tunnel.log"
SSHD_LOG="$TMP/sshd.log"
SSHD_PID=""
TUNNEL_PID=""
CLEANED=0
cleanup() {
  [[ "$CLEANED" == 1 ]] && return
  CLEANED=1
  set +e
  echo
  echo "Stopping TERMUX-REMOTE and revoking this session's temporary access..."
  [[ -n "$TUNNEL_PID" ]] && kill "$TUNNEL_PID" 2>/dev/null
  [[ -n "$SSHD_PID" ]] && kill "$SSHD_PID" 2>/dev/null
  [[ -n "$TUNNEL_PID" ]] && wait "$TUNNEL_PID" 2>/dev/null
  [[ -n "$SSHD_PID" ]] && wait "$SSHD_PID" 2>/dev/null
  rm -f "$BASE/session.pid"
  rm -rf "$TMP"
  echo "Session stopped. Temporary keys and access files removed."
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

printf '\nTERMUX-REMOTE v%s — FRIEND DEVICE\n' "$REPO_VERSION"
echo "This shares an interactive shell on THIS Termux device with the person you give the token to."
read -r -p "Type YES to start a temporary session: " CONFIRM
[[ "$CONFIRM" == "YES" ]] || { echo "Cancelled."; exit 0; }

USER_NAME="$(id -un)"
PORT_LOCAL=8022

echo "[1/4] Creating one-time SSH credentials..."
ssh-keygen -q -t ed25519 -N "" -C "termux-remote-one-time" -f "$TMP/client_key"
cp "$TMP/client_key.pub" "$AUTHFILE"
chmod 600 "$AUTHFILE"
ssh-keygen -q -t ed25519 -N "" -C "termux-remote-host-one-time" -f "$HOSTKEY"
chmod 600 "$HOSTKEY"
HOST_FP="$(ssh-keygen -lf "$HOSTKEY.pub" | awk '{print $2}')"

cat > "$WRAPPER" <<EOF2
#!$PREFIX/bin/bash
if [[ -n "\${SSH_ORIGINAL_COMMAND:-}" ]]; then
  echo "Remote commands are disabled; use an interactive shell only."
  exit 1
fi
exec "\${SHELL:-$PREFIX/bin/bash}" -l
EOF2
chmod 700 "$WRAPPER"

echo "[2/4] Starting temporary SSH server on localhost:$PORT_LOCAL..."
"$PREFIX/bin/sshd" -D -e -p "$PORT_LOCAL" -h "$HOSTKEY" \
  -o "ListenAddress=127.0.0.1" \
  -o "AuthorizedKeysFile=$AUTHFILE" \
  -o "PubkeyAuthentication=yes" \
  -o "PasswordAuthentication=no" \
  -o "KbdInteractiveAuthentication=no" \
  -o "PermitRootLogin=no" \
  -o "PermitTTY=yes" \
  -o "StrictModes=no" \
  -o "ForceCommand=$WRAPPER" \
  -o "AllowTcpForwarding=no" \
  -o "X11Forwarding=no" \
  >"$SSHD_LOG" 2>&1 &
SSHD_PID=$!
echo "$SSHD_PID" > "$BASE/session.pid"
sleep 2
if ! kill -0 "$SSHD_PID" 2>/dev/null; then
  echo "ERROR: sshd failed to start:"; cat "$SSHD_LOG"; exit 1
fi

echo "[3/4] Opening temporary Pinggy TCP tunnel..."
echo "Keep this screen open. Press Ctrl+C here to end the session."
ssh -p 443 -o BatchMode=yes -o ExitOnForwardFailure=yes \
  -o ServerAliveInterval=30 -o ServerAliveCountMax=3 \
  -o StrictHostKeyChecking=accept-new -T \
  -R "0:127.0.0.1:$PORT_LOCAL" tcp@free.pinggy.io \
  </dev/null > >(tee "$LOG") 2>&1 &
TUNNEL_PID=$!

HOST=""; PUBLIC_PORT=""
for _ in $(seq 1 60); do
  kill -0 "$TUNNEL_PID" 2>/dev/null || { echo "ERROR: tunnel stopped:"; cat "$LOG"; exit 1; }
  ENDPOINT="$(grep -Eo 'tcp://[^[:space:]]+' "$LOG" 2>/dev/null | tail -n 1 | sed 's/[),]$//' || true)"
  if [[ "$ENDPOINT" == tcp://*:* ]]; then
    ENDPOINT="${ENDPOINT#tcp://}"; HOST="${ENDPOINT%:*}"; PUBLIC_PORT="${ENDPOINT##*:}"
    if [[ "$HOST" =~ ^[A-Za-z0-9.-]+$ && "$PUBLIC_PORT" =~ ^[0-9]+$ ]]; then break; fi
  fi
  sleep 1
done
if [[ -z "$HOST" || -z "$PUBLIC_PORT" ]]; then
  echo "ERROR: Could not detect Pinggy TCP endpoint. Review the tunnel output."; exit 1
fi

# The token is a bearer credential: send it only to the intended controller privately.
KEY_B64="$(base64 "$TMP/client_key" | tr -d '\n')"
PAYLOAD="TRM1|$HOST|$PUBLIC_PORT|$USER_NAME|$HOST_FP|$KEY_B64"
TOKEN="$(printf '%s' "$PAYLOAD" | base64 | tr -d '\n')"

echo "[4/4] Session ready. Share this one-time token privately:"
echo "--------------------- TOKEN START ---------------------"
echo "$TOKEN"
echo "---------------------- TOKEN END ----------------------"
echo "The token grants an interactive shell on this device until you stop this screen."
wait "$TUNNEL_PID"
