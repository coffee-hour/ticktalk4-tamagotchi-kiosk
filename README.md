# Android Watch Pet Kiosk (TickTalk 3, 4, 5, Wear OS, any Android)

Turns an Android watch into a dedicated virtual pet device. It works with any TickTalk model (TickTalk 3, 4, 5, and others), Wear OS watches, and other Android devices. The setup connects to the watch, installs the pet app, turns off the stock home app, and makes the pet app the home screen.

## Windows: quickest path
1. On this page, click the green Code button, then Download ZIP.
2. Right-click the ZIP, choose Extract All, then Extract.
3. Open the extracted folder.
4. For Wi-Fi: double-click run-wifi.bat. Type the watch IP address and press Enter, or just press Enter to use 192.168.4.231.
5. For USB: double-click run.bat. When asked for a watch IP, press Enter to wait for a USB cable instead.

## Linux or macOS
1. On this page, click the green Code button, then Download ZIP.
2. Unzip it, for example: unzip ticktalk4-tamagotchi-kiosk-main.zip
3. Go into the folder and run: cd ticktalk4-tamagotchi-kiosk-main && bash run.sh

## Turn on debugging on the watch first
1. Settings > About (or About phone/watch) > tap Build number 7 times to turn on Developer options.
2. Open Developer options and turn on USB debugging.
3. For Wi-Fi: also turn on Wireless debugging, and note the IP address shown there.

## Connecting
Direct IP (Wi-Fi): the watch and the computer must be on the same Wi-Fi network. Enter the watch IP when asked, for example 192.168.4.231. The script runs adb connect to IP:5555. If the watch asks for a pairing code the first time, pass it on the command line:
- Windows: run.bat -PairAddress 192.168.4.231:37123 -PairCode 123456
- Linux or macOS: bash run.sh --pair 192.168.4.231:37123 123456

USB: plug the watch in with a cable and tap Allow on the "Allow USB debugging?" prompt. Then run run.bat and press Enter at the IP prompt.

If several devices are connected, the script lists them and asks which one to set up.

## Home app handling
The script reads the current home app from the watch. If one stock home app is found, it turns that off. If several are found, it lists them and asks which to turn off. The pet app is then set as the default home. If the watch ignores this, reboot it and check again.

## Pet app
The script downloads Critters Classic v0.1.0 (MIT licensed) from https://github.com/Desvelao/critters/releases/tag/v0.1.0 and checks its SHA-256 before installing. To use a different pet app, put a local APK at ticktalk4/apk/kiosk.apk.

## Undo or reset
To restore the stock home app, run adb shell pm enable --user 0 <package>. Re-run the script after a factory reset.

## Status
Not yet tested on a physical watch. The IP connect, device selection, and home-app steps use standard Android commands and may behave differently on specific watch firmware. The bash script (run.sh) still has the older prompts and does not yet ask for a watch IP. Details are in ticktalk4/README.md.