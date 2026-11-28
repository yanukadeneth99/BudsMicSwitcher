#!/bin/zsh
# WHAT: builds the app, copies it to ~/Applications and starts it at every login through a LaunchAgent. WHY: a LaunchAgent is a plain, visible text file that also restarts the app if it ever crashes.
set -euo pipefail
cd "$(dirname "$0")"

# WHY: with sudo the app would be installed for the root user and run with admin rights it does not need. It must run as you.
if [[ $EUID -eq 0 ]]; then
  echo "Please run ./install.sh without sudo." >&2
  exit 1
fi

# WHY: your home folder path is written into an XML file below; these characters would break that file.
if [[ "$HOME" == *[\<\>\&]* ]]; then
  echo "Your home folder path contains < > or &, which this installer does not support." >&2
  exit 1
fi

./build.sh
mkdir -p ~/Applications ~/Library/LaunchAgents ~/Library/Logs
rm -rf ~/Applications/BudsMicSwitcher.app
cp -R build/BudsMicSwitcher.app ~/Applications/

PLIST=~/Library/LaunchAgents/io.yashura.budsmicswitcher.plist
cat > "$PLIST" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>io.yashura.budsmicswitcher</string>
  <key>ProgramArguments</key><array><string>$HOME/Applications/BudsMicSwitcher.app/Contents/MacOS/BudsMicSwitcher</string></array>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><dict><key>SuccessfulExit</key><false/></dict>
  <key>StandardOutPath</key><string>$HOME/Library/Logs/BudsMicSwitcher.log</string>
  <key>StandardErrorPath</key><string>$HOME/Library/Logs/BudsMicSwitcher.log</string>
</dict>
</plist>
PLIST

# WHY bootout first: lets you re-run this script after changes without a "service already loaded" error.
launchctl bootout gui/$(id -u)/io.yashura.budsmicswitcher 2>/dev/null || true
launchctl bootstrap gui/$(id -u) "$PLIST"
echo "Installed. Log: ~/Library/Logs/BudsMicSwitcher.log"
