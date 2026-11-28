#!/bin/zsh
# WHAT: prints docs/guide.html to docs/BudsMicSwitcher-User-Guide.pdf. WHY: Chrome's built-in PDF printer keeps the design exactly as in the browser and needs no extra tools.
set -euo pipefail
cd "$(dirname "$0")"
CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
"$CHROME" --headless --disable-gpu --no-pdf-header-footer --print-to-pdf="$PWD/BudsMicSwitcher-User-Guide.pdf" "file://$PWD/guide.html" >/dev/null 2>&1
echo "Made docs/BudsMicSwitcher-User-Guide.pdf"
