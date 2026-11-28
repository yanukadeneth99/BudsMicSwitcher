#!/bin/zsh
# WHAT: turns branding/logo.svg into Assets/AppIcon.icns (the icon Finder shows for the app). WHY: uses Google Chrome to draw the SVG and Apple's built-in sips and iconutil tools, so no extra software is needed. Only needed when the logo changes.
set -euo pipefail
cd "$(dirname "$0")/.."

CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"
WORK=$(mktemp -d)
ICONSET="$WORK/AppIcon.iconset"
mkdir -p "$ICONSET" Assets

# WHY a small HTML wrapper: Chrome's screenshot needs a page exactly 1024x1024 with no margin.
print '<html style="background:transparent"><body style="margin:0;background:transparent"><img src="'"$PWD"'/branding/logo.svg" width="1024" height="1024"></body></html>' > "$WORK/icon.html"
"$CHROME" --headless --disable-gpu --hide-scrollbars --default-background-color=00000000 --window-size=1024,1024 --screenshot="$WORK/icon_1024.png" "file://$WORK/icon.html" >/dev/null 2>&1

# WHY these sizes: macOS expects each size at 1x and 2x inside an .iconset folder.
for size in 16 32 128 256 512; do
  sips -z $size $size "$WORK/icon_1024.png" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) "$WORK/icon_1024.png" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o Assets/AppIcon.icns
cp "$WORK/icon_1024.png" branding/logo.png
rm -rf "$WORK"
echo "Made Assets/AppIcon.icns and branding/logo.png"
