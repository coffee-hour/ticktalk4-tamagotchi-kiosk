# TickTalk 4 Tamagotchi Kiosk

Turns a TickTalk 4 kids' watch into a dedicated virtual pet device. Plug the watch in and run one command. The script downloads the pet app, checks its SHA-256, installs it, disables the stock launcher, and makes the pet app the default home screen. It also downloads adb if it is not installed.

Pet app: Critters Classic v0.1.0 by Desvelao, MIT licensed. Source and release: https://github.com/Desvelao/critters/releases/tag/v0.1.0 . Pinned APK: critters-classic-0.1.0-5f2038b.apk, SHA-256 6c3de0dac68d2d5d44162db8d655ed36051327e519d8f9a300719ace30422dfa. The APK is not stored in this repo. The script downloads it from the release page.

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

## Overrides (optional)
Set PKG and ACT (bash) or -PackageName and -ActivityName (PowerShell) to force a package or activity. Set APK or -ApkPath to use a local APK instead.

## Undo
Run `adb shell pm enable --user 0 <stock.launcher.package>` to restore the stock launcher. Re-running the script after a factory reset is required, since the watch clears these settings.

## Status
Not yet tested on a physical TickTalk 4. The APK was downloaded and its checksum matches the published SHA256SUMS. I could not inspect its manifest from this environment, so the package and activity are detected after install. The HOME-activity commands (cmd package set-home-activity, pm disable-user) may behave differently on this firmware. Critters is a mobile game with a phone-oriented UI, so check that it fits the watch's screen.
