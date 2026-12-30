# TickTalk 4 Tamagotchi Kiosk

Sets a TickTalk 4 kids' watch up as a dedicated Tamagotchi device over ADB. It installs a Tamagotchi APK, disables the stock launcher, and makes the Tamagotchi the default HOME activity.

## Requirements
- Android platform-tools (adb) on PATH. Windows: https://developer.android.com/tools/releases/platform-tools
- On the watch: Settings > About > tap Build number until Developer mode is on, then enable USB debugging. Plug in via USB and accept the RSA prompt.
- A Tamagotchi APK you have the right to install, plus its package name and launcher activity.

## Windows (PowerShell), one-liner
Run in PowerShell from the repo folder:
```
powershell -ExecutionPolicy Bypass -File .\ticktalk4\setup-ticktalk4.ps1 -ApkPath "C:\path\tamagotchi.apk" -PackageName "com.example.tamagotchi" -ActivityName "com.example.tamagotchi/.MainActivity"
```

## Linux / macOS / WSL, one-liner
```
chmod +x ticktalk4/setup-ticktalk4.sh && ./ticktalk4/setup-ticktalk4.sh /path/tamagotchi.apk com.example.tamagotchi com.example.tamagotchi/.MainActivity
```

## Finding the package and activity
`aapt dump badging tamagotchi.apk` shows the package name and launchable-activity.

## Notes
- Replace the placeholder package and activity with the real values for your APK.
- The script does not download an APK. Supply one you have legitimate access to.
- Undo: `adb shell pm enable <original.launcher.package>` restores the disabled launcher.
- Re-run after a factory reset.
- Not yet tested on a physical TickTalk 4. The HOME-activity commands rely on Android's cmd package shell and may differ on this firmware.
