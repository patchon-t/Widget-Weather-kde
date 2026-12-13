#!/bin/sh
# Install or update the widget for the current user (Plasma 6).
set -e
cd "$(dirname "$0")"
ID=com.github.patchont.winweather
if kpackagetool6 -t Plasma/Applet -l 2>/dev/null | grep -qx "$ID"; then
    kpackagetool6 -t Plasma/Applet -u package
    echo "Updated. Restart Plasma to load the new version:  systemctl --user restart plasma-plasmashell"
else
    kpackagetool6 -t Plasma/Applet -i package
    echo "Installed. Right-click the panel → Add or Manage Widgets… → search \"Windows Weather\"."
fi
