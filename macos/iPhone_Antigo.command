#!/bin/bash
# iPhone_Antigo.command - creates and opens an iPhone simulator using the OLDEST iOS runtime usable on this Mac (iOS 15.0 is blocked on macOS 26).
# Optional: OLD_IOS=17.5 ./iPhone_Antigo.command  -> downloads that iOS runtime first (several GB).
set -u
say() { printf '\n\033[1m%s\033[0m\n' "$*"; }
die() { printf '\n\033[31mERROR: %s\033[0m\n' "$*"; read -r -p "Press Enter to close..." _; exit 1; }
[ "$(uname)" = "Darwin" ] || die "macOS only."
xcrun --find simctl >/dev/null 2>&1 || die "Full Xcode not found."
if [ -n "${OLD_IOS:-}" ]; then
  say "Downloading iOS $OLD_IOS runtime..."
  xcodebuild -downloadPlatform iOS -buildVersion "$OLD_IOS" || echo "Download failed; using what is installed."
fi
say "Looking for the oldest iOS runtime that works on this Mac"
RT="$(xcrun simctl list runtimes -j | python3 -c '
import json,sys
d=json.load(sys.stdin)
r=[x for x in d.get("runtimes",[]) if x.get("isAvailable") and x.get("identifier","").startswith("com.apple.CoreSimulator.SimRuntime.iOS")]
k=lambda x:[int(p) if p.isdigit() else 0 for p in x.get("version","0").split(".")]
r.sort(key=k)
print((r[0]["identifier"]+" "+r[0]["version"]) if r else "")')"
[ -n "$RT" ] || die "No usable iOS runtime. Xcode > Settings > Components: install an iOS older than 26 (e.g. 17 or 18). Runtimes marked unavailable (like iOS 15.0 on macOS 26) cannot be used."
RTID="${RT%% *}"; echo "Runtime: $RT"
say "Trying iPhone models from oldest to newest until one is compatible"
NAME="iPhone Antigo Auto Hackintosh"
xcrun simctl shutdown all >/dev/null 2>&1
xcrun simctl delete "$NAME" >/dev/null 2>&1
UDID=""
for DT in $(xcrun simctl list devicetypes -j | python3 -c '
import json,sys,re
d=json.load(sys.stdin)
t=[x for x in d.get("devicetypes",[]) if x.get("productFamily")=="iPhone"]
for x in t: print(x["identifier"])'); do
  UDID="$(xcrun simctl create "$NAME" "$DT" "$RTID" 2>/dev/null)" && { echo "Device type: $DT"; break; }
  UDID=""
done
[ -n "$UDID" ] || die "No iPhone model is compatible with this runtime."
say "Booting"
xcrun simctl boot "$UDID" || die "Could not boot."
open -a Simulator
xcrun simctl bootstatus "$UDID" -b
echo "Done: $NAME (iOS ${RT#* })"
