#!/bin/sh
# Renders icon.html into assets/icon/ (run from the app folder), then:
#   dart run flutter_launcher_icons && dart run flutter_native_splash:create
CHROME="/c/Program Files (x86)/Google/Chrome/Application/chrome.exe"
[ -f "$CHROME" ] || CHROME="/c/Program Files/Google/Chrome/Application/chrome.exe"
for mode in full fg; do
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --default-background-color=00000000 \
    --window-size=1024,1024 --screenshot="$(cygpath -w "$PWD/assets/icon/icon_$mode.png")" \
    "file:///$(cygpath -m "$PWD")/tool/icon/icon.html?mode=$mode" 2>/dev/null
done
