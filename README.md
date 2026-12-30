# Android Watch Pet Kiosk (TickTalk 3, 4, 5, Wear OS, any Android)

Turns an Android watch into a dedicated virtual pet device. It works with any TickTalk model (TickTalk 3, 4, 5, and others), Wear OS watches, and other Android devices. The setup detects the connected device, installs the pet app, turns off the stock home app, and makes the pet app the home screen.

## Windows: 4 steps
1. On this page, click the green Code button, then Download ZIP.
2. Right-click the downloaded ZIP, choose Extract All, then Extract.
3. Open the extracted folder and double-click run.bat.
4. Follow the messages in the black window. It stays open at the end.

## Linux or macOS: 3 steps
1. On this page, click the green Code button, then Download ZIP.
2. Unzip it, for example: unzip ticktalk4-tamagotchi-kiosk-main.zip
3. Go into the folder and run: cd ticktalk4-tamagotchi-kiosk-main && bash run.sh

## Step 1 on the watch: turn on debugging
1. Settings > About (or About phone/watch) > tap Build number 7 times to turn on Developer options.
2. Open Developer options and turn on USB debugging.
3. For Wi-Fi only watches: also turn on Wireless debugging. Note the IP address and port shown there.

## Connecting
USB: plug the watch in with a cable and tap Allow on the "Allow USB debugging?" prompt. Then run the script.

Wi-Fi (no cable): both the watch and computer must be on the same Wi-Fi network. When the script asks "Wi-Fi IP:PORT", type the address from Wireless debugging, for example 192.168.1.50:37123. If the watch asks for a pairing code the first time, pass it on the command line:
- Windows: run.bat -PairAddress 192.168.1.50:37123 -PairCode 123456
- Linux or macOS: bash run.sh --pair 192.168.1.50:37123 123456
After pairing, use the connect address shown on the main Wireless debugging screen:
- Windows: run.bat -Connect 192.168.1.50:5555
- Linux or macOS: bash run.sh --connect 192.168.1.50:5555

If the watch has several connected devices, the script lists them and asks which one to set up.

## Home app handling
The script reads the current home app from the watch. If one stock home app is found, it turns that off. If several are found, the script lists them and asks which to turn off. The pet app is then set as the default home. If the watch ignores this, reboot it and check again.

## Pet app
The script downloads Critters Classic v0.1.0 (MIT licensed) from https://github.com/Desvelao/critters/releases/tag/v0.1.0 and checks its SHA-256 before installing. To use a different pet app, put a local APK at ticktalk4/apk/kiosk.apk, or pass APK=... (bash) or -ApkPath (PowerShell).

## Undo or reset
To restore the stock home app, run adb shell pm enable --user 0 <package>. Re-run the script after a factory reset.

## Status
Not yet tested on a physical watch. The Wi-Fi, device selection, and home-app steps are based on standard Android commands and may behave differently on specific watch firmware. Details are in ticktalk4/README.md.