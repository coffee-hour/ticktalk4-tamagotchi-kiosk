# TickTalk 4 Tamagotchi Kiosk

Turns a TickTalk 4 kids' watch into a dedicated virtual pet device. Plug the watch in and run one command. The script installs the pet app from apk/kiosk.apk, disables the stock launcher, and makes the pet app the default home screen. It downloads adb automatically if it is not installed.

## One-liner

Windows (PowerShell):
```
git clone https://github.com/coffee-hour/ticktalk4-tamagotchi-kiosk.git; cd ticktalk4-tamagotchi-kiosk\ticktalk4; powershell -ExecutionPolicy Bypass -File .\setup-ticktalk4.ps1
```

Linux, macOS, or WSL:
```
git clone https://github.com/coffee-hour/ticktalk4-tamagotchi-kiosk.git && cd ticktalk4-tamagotchi-kiosk/ticktalk4 && chmod +x setup-ticktalk4.sh && ./setup-ticktalk4.sh
```

## One-time watch setup
Settings > About > tap Build number 7 times, then enable USB debugging in Developer options. Plug in by USB and tap Allow on the RSA prompt.

## Pet APK
The script installs apk/kiosk.apk. The package and launcher activity are detected automatically after install, so no names need to be typed. The apk/ folder is empty in this repository. Add a pet APK you have the right to redistribute or install as apk/kiosk.apk before running. Until then the script stops with a clear message.

## Overrides (optional)
Set PKG and ACT (bash) or -PackageName and -ActivityName (PowerShell) to force a package or activity. Set APK to use a different file.

## Undo
Run `adb shell pm enable --user 0 <stock.launcher.package>` to restore the stock launcher. Re-running the script after a factory reset is required, since the watch clears these settings.

## Status
Not yet tested on a physical TickTalk 4. The HOME-activity commands (cmd package set-home-activity, pm disable-user) may behave differently on this firmware.
