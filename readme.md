TERMUX-REMOTE

Remote Assistance for Termux using SSH

TERMUX-REMOTE is an SSH-based remote assistance project for Android devices running Termux.

It provides a manually started remote session with temporary SSH credentials.

Features

- One-command setup
- SSH-based connection
- Manual session activation
- Temporary authentication keys
- Interactive remote terminal
- Session cleanup
- No root required
- Android and Termux support

Repository Structure

termux-remote/
├── remote.sh
├── controller.sh
├── install.sh
├── uninstall.sh
└── README.md

Requirements

- Android device
- Termux
- Internet connection
- GitHub repository access
- User permission on the remote device

1. Remote Device Setup

The remote device owner starts the session manually.

pkg update -y && pkg install -y curl

Run the remote setup script from the official repository after reviewing its contents.

The script prepares the SSH session and displays the temporary connection information.

Keep Termux open while the session is active.

2. Controller Setup

On the controller device, install the required SSH package:

pkg update -y && pkg install -y openssh

Run "controller.sh" from the repository.

Enter the connection token provided by the remote device owner.

Verify the SSH host fingerprint before accepting the connection.

3. Session Management

Action| Description
Start| Remote owner starts the session
Connect| Controller connects using the token
Disconnect| Controller exits the shell
Stop| Remote owner stops the session
Cleanup| Temporary session credentials are removed

Security

- Remote sessions require manual activation.
- Authentication uses SSH keys.
- Never publish connection tokens or private keys.
- Verify host fingerprints.
- Remote access is visible to the device owner.
- Disconnect when assistance is complete.
- Do not use this project to access devices without permission.

Limitations

- Internet connectivity is required.
- Tunnel availability depends on the tunnel provider.
- Android background restrictions may interrupt sessions.
- Full shell access is limited to the Termux application environment and its permissions.

Disclaimer

TERMUX-REMOTE is intended for authorized remote assistance, learning, and personal device administration.

The remote device owner must understand and approve every remote session.

Repository

GitHub: https://github.com/mskgamerz03-lgtm/termux-remote

Project: TERMUX-REMOTE

Version: 1.0.0

Platform: Android / Termux
