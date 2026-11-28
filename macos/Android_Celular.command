#!/bin/bash
# Shows the Android phone screen on the Mac and lets you tap/type with mouse and keyboard (USB cable).
if ! command -v scrcpy >/dev/null 2>&1; then
  command -v brew >/dev/null 2>&1 || { echo "Install Homebrew first: https://brew.sh"; read -r -p "Enter..." _; exit 1; }
  brew install android-platform-tools scrcpy || { read -r -p "Install failed. Enter..." _; exit 1; }
fi
echo "Phone: tap Build number 7 times, turn ON USB debugging, plug the cable and tap Allow."
scrcpy --stay-awake --turn-screen-off
read -r -p "Press Enter to close..." _
