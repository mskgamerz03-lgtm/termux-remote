# TERMUX-REMOTE

Remote assistance for Termux using an authorized, temporary SSH session.

TERMUX-REMOTE is an SSH-based remote assistance project for Android devices running Termux. It provides a manually approved session with temporary SSH credentials and a private bearer token.

## Features

- One-command install
- Simple `termux-remote` and `termux-controller` commands
- Session status and stop commands
- Manual session approval
- Temporary SSH host and client keys
- Interactive remote terminal
- Automatic and manual session cleanup
- Host fingerprint verification
- No root required
- Android and Termux support

## Repository Structure

```text
termux-remote/
├── remote.sh
├── controller.sh
├── install.sh
├── uninstall.sh
└── readme.md
```

## Requirements

- Android device
- Termux
- Internet connection
- GitHub repository access
- User permission on the remote device

## Quick Install

Run this in Termux on either device:

```bash
pkg update -y
pkg install -y git
git clone https://github.com/mskgamerz03-lgtm/termux-remote.git
bash ~/termux-remote/install.sh
```

The installer creates these commands:

| Command | Purpose |
|---|---|
| `termux-remote` | Start a session |
| `termux-remote status` | Check session status |
| `termux-remote stop` | Stop a session |
| `termux-controller --token "TOKEN"` | Connect from the controller |

## Remote Device Setup

The remote device owner starts the session manually:

```bash
termux-remote
```

Type `YES` to confirm. The script creates temporary SSH credentials and opens a Pinggy TCP tunnel. Keep Termux open while the session is active.

Share the displayed token **only** with the intended controller, preferably through a private channel.

## Controller Setup

Install Termux and run:

```bash
pkg update -y
pkg install -y openssh
termux-controller --token "YOUR_TOKEN"
```

Alternatively, run `termux-controller` and enter the token when prompted.

The controller verifies the SSH host fingerprint before opening the remote shell.

## Session Management

| Action | Description |
|---|---|
| Start | Remote owner runs `termux-remote` |
| Status | Remote owner runs `termux-remote status` |
| Connect | Controller runs `termux-controller --token "TOKEN"` |
| Disconnect | Controller exits with `Ctrl+D` |
| Stop | Remote owner runs `termux-remote stop` |
| Cleanup | Temporary credentials and session files are removed |

## Security

- Remote sessions require manual approval.
- Authentication uses SSH keys.
- Never publish connection tokens or private keys.
- Verify host fingerprints before connecting.
- The remote access owner should keep the Termux screen open and visible.
- Disconnect and stop the session when assistance is complete.
- Do not use this project to access devices without explicit permission.

## Limitations

- Internet connectivity is required.
- Tunnel availability depends on the Pinggy service.
- Android background restrictions may interrupt sessions.
- Shell access is limited to the Termux application environment.

## Disclaimer

TERMUX-REMOTE is intended for authorized remote assistance, learning, and personal device administration.

The remote device owner must understand and approve every remote session.

## Repository

GitHub: https://github.com/mskgamerz03-lgtm/termux-remote

**Version:** 1.1.0
