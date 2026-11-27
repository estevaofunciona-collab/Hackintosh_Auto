#!/bin/bash
# iPhone_Simulator.command - creates and opens an iPhone simulator on macOS (Xcode's iOS Simulator).
# This is the iOS SIMULATOR that Xcode provides, not a real iPhone VM. macOS only.
# Needs Xcode (App Store or developer.apple.com) and several GB of free disk space.
set -u
cd "$(dirname "$0")" 2>/dev/null || true

say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
die() { printf '\n\033[31mERROR: %s\033[0m\n' "$*"; read -r -p "Press Enter to close..." _; exit 1; }

[ "$(uname)" = "Darwin" ] || die "This only runs on macOS."
command -v python3 >/dev/null 2>&1 || die "python3 not found. Run: xcode-select --install"

say "1/5  Checking Xcode"
DEV="$(xcode-select -p 2>/dev/null)"
if [ -z "$DEV" ] || ! xcrun --find simctl >/dev/null 2>&1; then
  echo "Xcode (with the iOS Simulator) was not found."
  echo "Install Xcode from the App Store (or developer.apple.com/download), open it once,"
  echo "accept the license, then run this script again."
  open "https://developer.apple.com/xcode/" 2>/dev/null
  die "Xcode missing."
fi
echo "Developer dir: $DEV"
case "$DEV" in
  *CommandLineTools*) die "Only the Command Line Tools are installed. Install the full Xcode app first." ;;
esac
sudo xcodebuild -license check >/dev/null 2>&1 || { echo "Accepting the Xcode license (needs your password)..."; sudo xcodebuild -license accept || die "License not accepted."; }

say "2/5  Looking for an installed iOS runtime"
pick_runtime() {
  xcrun simctl list runtimes -j 2>/dev/null | python3 -c '
import json,sys
d=json.load(sys.stdin)
r=[x for x in d.get("runtimes",[]) if x.get("isAvailable") and x.get("identifier","").startswith("com.apple.CoreSimulator.SimRuntime.iOS")]
def key(x): return [int(p) if p.isdigit() else 0 for p in x.get("version","0").split(".")]
r.sort(key=key)
print(r[-1]["identifier"] if r else "")
'
}
RUNTIME="$(pick_runtime)"
if [ -z "$RUNTIME" ]; then
  echo "No iOS runtime installed. Downloading it with Xcode (several GB, needs internet)..."
  xcodebuild -downloadPlatform iOS || die "Could not download the iOS runtime. Open Xcode > Settings > Components and install iOS there."
  RUNTIME="$(pick_runtime)"
fi
[ -n "$RUNTIME" ] || die "Still no iOS runtime. Open Xcode > Settings > Components and install iOS."
echo "Runtime: $RUNTIME"

say "3/5  Picking the newest iPhone model this runtime supports"
DEVTYPE="$(xcrun simctl list devicetypes -j | python3 -c '
import json,sys
d=json.load(sys.stdin)
t=[x for x in d.get("devicetypes",[]) if x.get("productFamily")=="iPhone"]
pref=[x for x in t if "Pro" in x["name"] and "Max" not in x["name"]] or t
print(pref[-1]["identifier"] if pref else "")
')"
[ -n "$DEVTYPE" ] || die "No iPhone device type found."
echo "Device type: $DEVTYPE"

say "4/5  Creating the simulator"
NAME="iPhone Auto Hackintosh"
UDID="$(xcrun simctl list devices -j | python3 -c '
import json,sys
n=sys.argv[1]
d=json.load(sys.stdin)
for v in d.get("devices",{}).values():
    for x in v:
        if x.get("name")==n and x.get("isAvailable"): print(x["udid"]); sys.exit()
' "$NAME")"
if [ -z "$UDID" ]; then
  UDID="$(xcrun simctl create "$NAME" "$DEVTYPE" "$RUNTIME")" || die "simctl create failed."
  echo "Created: $UDID"
else
  echo "Already exists: $UDID"
fi

say "5/5  Starting it"
xcrun simctl boot "$UDID" 2>/dev/null || true
open -a Simulator --args -CurrentDeviceUDID "$UDID"
echo
echo "Done. The iPhone simulator window should open."
echo "Tip: on a Hackintosh with a GPU that has no acceleration it can be very slow."
read -r -p "Press Enter to close..." _
