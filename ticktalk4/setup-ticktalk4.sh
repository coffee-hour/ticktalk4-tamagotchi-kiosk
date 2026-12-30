#!/usr/bin/env bash
# setup-ticktalk4.sh - Zero-argument setup: turns a TickTalk 4 watch into a dedicated pet kiosk over ADB (Linux/macOS/WSL).
# Run with no arguments: ./setup-ticktalk4.sh
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
APK="${APK:-$DIR/apk/kiosk.apk}"
PKG="${PKG:-}"; ACT="${ACT:-}"

if [ -n "${ADB:-}" ]; then :
elif command -v adb >/dev/null 2>&1; then ADB=adb
elif [ -x "$DIR/platform-tools/adb" ]; then ADB="$DIR/platform-tools/adb"
else
  echo "adb not found. Downloading portable platform-tools..."
  case "$(uname -s)" in
    Darwin) URL="https://dl.google.com/android/repository/platform-tools-latest-darwin.zip" ;;
    *) URL="https://dl.google.com/android/repository/platform-tools-latest-linux.zip" ;;
  esac
  curl -fsSL "$URL" -o "$DIR/platform-tools.zip"
  unzip -oq "$DIR/platform-tools.zip" -d "$DIR" && rm -f "$DIR/platform-tools.zip"
  ADB="$DIR/platform-tools/adb"
fi

[ -f "$APK" ] || { echo "No pet APK found at $APK. Place a FOSS virtual pet APK there as apk/kiosk.apk and re-run." >&2; exit 1; }

echo "Waiting for TickTalk 4 (USB debugging on, accept the prompt on the watch)..."
"$ADB" start-server >/dev/null 2>&1
state=""
for _ in $(seq 1 60); do
  state=$("$ADB" get-state 2>/dev/null || true)
  [ "$state" = "device" ] && break
  sleep 2
done
[ "$state" = "device" ] || { echo "No authorized ADB device found." >&2; exit 1; }

home_of() { "$ADB" shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME" 2>/dev/null | tr -d '\r' | grep '/' | tail -1 | cut -d/ -f1 || true; }
old="$(home_of)"
before="$("$ADB" shell pm list packages -3 | tr -d '\r')"

echo "Installing $APK ..."
out=$("$ADB" install -r "$APK" 2>&1 || true)
echo "$out" | grep -q Success || { echo "Install failed: $out" >&2; exit 1; }

if [ -z "$PKG" ]; then
  after="$("$ADB" shell pm list packages -3 | tr -d '\r')"
  PKG=$(comm -13 <(echo "$before" | sort) <(echo "$after" | sort) | sed 's/^package://' | head -1)
  [ -n "$PKG" ] || { echo "Could not detect package name. Re-run with PKG=... ACT=..." >&2; exit 1; }
fi
echo "Package: $PKG"

if [ -z "$ACT" ]; then
  ACT=$("$ADB" shell "cmd package resolve-activity --brief -c android.intent.category.LAUNCHER $PKG" 2>/dev/null | tr -d '\r' | grep '/' | tail -1 | tr -d ' ' || true)
  [ -n "$ACT" ] || { echo "Could not detect launcher activity. Re-run with ACT=..." >&2; exit 1; }
fi
echo "Launcher activity: $ACT"

if [ -n "$old" ] && [ "$old" != "$PKG" ]; then
  echo "Disabling stock launcher: $old"
  "$ADB" shell "pm disable-user --user 0 $old" >/dev/null || true
fi

echo "Setting $ACT as the kiosk home..."
"$ADB" shell "cmd package set-home-activity $ACT" >/dev/null
"$ADB" shell "input keyevent KEYCODE_HOME" >/dev/null || true
echo "Done. The watch now boots into the pet app. Re-run after a factory reset."
