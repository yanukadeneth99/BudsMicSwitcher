#!/bin/zsh
# WHAT: stops the app and removes everything install.sh added. WHY: one command to fully undo the install.
launchctl bootout gui/$(id -u)/io.yashura.budsmicswitcher 2>/dev/null || true
rm -f ~/Library/LaunchAgents/io.yashura.budsmicswitcher.plist
rm -rf ~/Applications/BudsMicSwitcher.app
echo "Uninstalled. Your mic setting is left as it is right now."
