#!/usr/bin/env bash
# setup-ticktalk4.sh - Turns a TickTalk 4 watch into a dedicated Tamagotchi kiosk over ADB (Linux/macOS/WSL).
# Usage: ./setup-ticktalk4.sh /path/tamagotchi.apk com.example.tamagotchi com.example.tamagotchi/.MainActivity
set -euo pipefail
APK="${1:?APK path required}"; PKG="${2:?package name required}"; ACT="${3:?activity component required}"
ADB="${ADB:-adb}"
command -v "$ADB" >/dev/null || { echo "adb not found. Install platform-tools." >&2; exit 1; }
[ -f "$APK" ] || { echo "APK not found: $APK" >&2; exit 1; }

echo "Waiting for TickTalk 4 (enable Developer options and USB debugging, accept the prompt)..."
"$ADB" start-server >/dev/null
state=""
for _ in $(seq 1 60); do
  state=$("$ADB" get-state 2>/dev/null || true)
  [ "$state" = "device" ] && break
  sleep 2
done
[ "$state" = "device" ] || { echo "No authorized ADB device found." >&2; exit 1; }

echo "Installing APK..."
out=$("$ADB" install -r "$APK" 2>&1 || true)
echo "$out" | grep -q Success || { echo "Install failed: $out" >&2; exit 1; }

old=$("$ADB" shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME" 2>/dev/null | tr -d '\r' | grep '/' | tail -1 | cut -d/ -f1 || true)
if [ -n "$old" ] && [ "$old" != "$PKG" ]; then
  echo "Disabling default launcher: $old"
  "$ADB" shell "pm disable-user --user 0 $old" >/dev/null
fi

echo "Setting $ACT as home activity..."
"$ADB" shell "cmd package set-home-activity $ACT" >/dev/null
"$ADB" shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME" | tr -d '\r'
"$ADB" shell "input keyevent KEYCODE_HOME" >/dev/null || true
echo "Done. Re-run after a factory reset."
