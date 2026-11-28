# Security Policy

## What the app can access

BudsMicSwitcher is designed to have as little power as possible:

- It **never records or reads audio**. It only reads *which* apps are using a microphone (their bundle IDs) and which audio devices exist.
- It changes **one setting**: the system's default input device.
- It makes **no network connections**. The only link it opens is the project page, and only when you click "Project page…" in its menu.
- It runs as your user, with no admin rights. `install.sh` writes only inside your home folder (`~/Applications`, `~/Library/LaunchAgents`, `~/Library/Logs`).
- The log file records only switch events (time, device name, and the bundle ID of the call app).

## Supported versions

Only the latest release receives security fixes.

## Reporting a vulnerability

Please **do not** open a public issue for security problems. Email **hello@yashura.io** with:

- a description of the issue and its impact,
- steps to reproduce,
- the version (shown in the app's menu).

You will get a reply within 7 days. Once a fix is released you will be credited, unless you prefer not to be.
