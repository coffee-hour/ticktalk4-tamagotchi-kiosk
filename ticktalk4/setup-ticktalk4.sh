#!/usr/bin/env bash
# setup-ticktalk4.sh - Universal Android / Wear OS / TickTalk kiosk setup over ADB (USB or Wi-Fi). Run with no arguments.
# Optional: --connect HOST[:PORT]   --pair HOST:PORT CODE   --serial SERIAL
set -euo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
APK_URL="${APK_URL:-https://github.com/Desvelao/critters/releases/download/v0.1.0/critters-classic-0.1.0-5f2038b.apk}"
APK_SHA256="${APK_SHA256:-6c3de0dac68d2d5d44162db8d655ed36051327e519d8f9a300719ace30422dfa}"
APK="${APK:-$DIR/apk/kiosk.apk}"
ACT="${ACT:-}"; PKG="${PKG:-}"; SERIAL="${ANDROID_SERIAL:-}"
CONNECT=""; PAIR_ADDR=""; PAIR_CODE=""
while [ $# -gt 0 ]; do
  case "$1" in
    --connect) CONNECT="$2"; shift 2 ;;
    --pair) PAIR_ADDR="$2"; PAIR_CODE="$3"; shift 3 ;;
    --serial) SERIAL="$2"; shift 2 ;;
    *) echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

say(){ printf '%s\n' "$*"; }
warn(){ printf 'WARNING: %s\n' "$*" >&2; }
ask(){ local a=""; if [ -t 0 ]; then read -r -p "$1" a || true; fi; printf '%s' "${a:-$2}"; }

if [ -n "${ADB:-}" ]; then :
elif command -v adb >/dev/null 2>&1; then ADB=adb
elif [ -x "$DIR/platform-tools/adb" ]; then ADB="$DIR/platform-tools/adb"
else
  say "adb not found. Downloading portable platform-tools..."
  case "$(uname -s)" in Darwin) P=darwin ;; *) P=linux ;; esac
  curl -fsSL "https://dl.google.com/android/repository/platform-tools-latest-$P.zip" -o "$DIR/platform-tools.zip"
  unzip -oq "$DIR/platform-tools.zip" -d "$DIR" && rm -f "$DIR/platform-tools.zip"
  ADB="$DIR/platform-tools/adb"
fi

if [ ! -f "$APK" ]; then
  say "Downloading pet app (Critters Classic v0.1.0)..."
  mkdir -p "$(dirname "$APK")"
  curl -fsSL "$APK_URL" -o "$APK"
fi
got=$( (sha256sum "$APK" 2>/dev/null || shasum -a 256 "$APK") | cut -d' ' -f1)
[ "$got" = "$APK_SHA256" ] || { echo "Checksum mismatch for $APK. Delete it and re-run." >&2; exit 1; }

"$ADB" start-server >/dev/null 2>&1 || true
if [ -n "$PAIR_ADDR" ]; then say "Pairing with $PAIR_ADDR..."; "$ADB" pair "$PAIR_ADDR" "$PAIR_CODE" || warn "Pairing failed."; fi
if [ -n "$CONNECT" ]; then say "Connecting to $CONNECT over Wi-Fi..."; "$ADB" connect "$CONNECT" || true; fi

list_devices(){ "$ADB" devices 2>/dev/null | tr -d '\r' | awk 'NR>1 && $2=="device"{print $1}'; }
if [ -z "$SERIAL" ]; then
  DEVS=(); tries=0
  while [ ${#DEVS[@]} -eq 0 ]; do
    mapfile -t DEVS < <(list_devices)
    [ ${#DEVS[@]} -gt 0 ] && break
    if [ $tries -eq 0 ]; then
      say "No authorized device yet. Plug the watch in by USB and accept the prompt,"
      say "or on the watch open Developer options > Wireless debugging and enter its IP:PORT."
      addr=$(ask "Wi-Fi IP:PORT (Enter to just wait for USB): " "")
      if [ -n "$addr" ]; then "$ADB" connect "$addr" >/dev/null 2>&1 || true; fi
    fi
    tries=$((tries+1))
    if [ $tries -ge 60 ]; then echo "No authorized ADB device found after 2 minutes." >&2; exit 1; fi
    sleep 2
  done
  if [ ${#DEVS[@]} -gt 1 ]; then
    say "Several devices found:"
    for i in "${!DEVS[@]}"; do say "  $((i+1))) ${DEVS[$i]}"; done
    n=$(ask "Choose a number [1]: " "1")
    case "$n" in ''|*[!0-9]*) n=1 ;; esac
    if [ "$n" -lt 1 ] || [ "$n" -gt ${#DEVS[@]} ]; then n=1; fi
    SERIAL="${DEVS[$((n-1))]}"
  else
    SERIAL="${DEVS[0]}"
  fi
fi

ash(){ "$ADB" -s "$SERIAL" shell "$@" 2>/dev/null | tr -d '\r' || true; }
prop(){ ash getprop "$1"; }
BRAND=$(prop ro.product.brand); MODEL=$(prop ro.product.model); OSVER=$(prop ro.build.version.release)
WEAR=$(ash pm list features | grep -c 'android.hardware.type.watch' || true)
say "Device: ${BRAND:-unknown} ${MODEL:-unknown}, Android ${OSVER:-unknown}, serial $SERIAL"
if [ "${WEAR:-0}" -gt 0 ]; then say "Type: Wear OS / Android watch"; else say "Type: Android device (no watch feature flag; continuing)"; fi
TT=$(ash pm list packages | grep -i ticktalk | sed 's/^package://' | tr '\n' ' ' || true)
if [ -n "$TT" ]; then say "TickTalk packages found: $TT"; fi

current_home(){ ash cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | grep '/' | tail -1 | cut -d/ -f1 | tr -d ' ' || true; }
home_list(){ { current_home; ash cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME | grep '/' | cut -d/ -f1 | tr -d ' '; } | awk 'NF && !s[$0]++' || true; }

say "Installing pet app..."
OUT=$("$ADB" -s "$SERIAL" install -r "$APK" 2>&1 || true)
echo "$OUT" | grep -q Success || { echo "Install failed: $OUT" >&2; exit 1; }
if [ -z "$PKG" ]; then PKG=$(ash pm list packages -3 | sed 's/^package://' | grep -i critters | head -1 || true); fi
[ -n "$PKG" ] || { echo "Could not detect the pet package. Re-run with PKG=..." >&2; exit 1; }
if [ -z "$ACT" ]; then ACT=$(ash cmd package resolve-activity --brief -c android.intent.category.LAUNCHER "$PKG" | grep '/' | tail -1 | tr -d ' ' || true); fi
[ -n "$ACT" ] || { echo "Could not detect the launcher activity. Re-run with ACT=..." >&2; exit 1; }
say "Pet app: $PKG  activity: $ACT"

CUR=$(current_home)
mapfile -t OPTS < <(home_list | grep -v -x "$PKG" || true)
STOCK=""; if [ ${#OPTS[@]} -gt 0 ]; then STOCK="${OPTS[0]}"; fi
if [ ${#OPTS[@]} -gt 1 ] && [ -t 0 ]; then
  say "More than one home app is installed (besides the pet app):"
  for i in "${!OPTS[@]}"; do t=""; if [ "${OPTS[$i]}" = "$CUR" ]; then t="  (current default)"; fi; say "  $((i+1))) ${OPTS[$i]}$t"; done
  n=$(ask "Turn off which one? [1]: " "1")
  case "$n" in ''|*[!0-9]*) n=1 ;; esac
  if [ "$n" -lt 1 ] || [ "$n" -gt ${#OPTS[@]} ]; then n=1; fi
  STOCK="${OPTS[$((n-1))]}"
fi
if [ -n "$STOCK" ] && [ "$STOCK" != "$PKG" ]; then
  say "Turning off stock home app: $STOCK"
  R=$(ash pm disable-user --user 0 "$STOCK")
  if ! echo "$R" | grep -q disabled; then warn "Could not disable $STOCK ($R). Continuing."; fi
fi

say "Setting $ACT as the kiosk home..."
ash cmd package set-home-activity "$ACT" >/dev/null
ash input keyevent KEYCODE_HOME >/dev/null
NOW=$(current_home)
if [ "$NOW" = "$PKG" ]; then say "Done: $PKG is now the home app."; else warn "Home app reports '$NOW', expected $PKG. Some firmware ignores set-home-activity. Reboot the watch and check; re-run if needed."; fi
say "Re-run after a factory reset."
