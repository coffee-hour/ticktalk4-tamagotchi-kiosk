# TickTalk 4 Tamagotchi Kiosk (details)

The easy way is in the root README: download the ZIP, extract it, then double-click run.bat on Windows or run bash run.sh on Linux or macOS.

This folder holds the scripts that run.bat and run.sh call:
- setup-ticktalk4.ps1 (Windows PowerShell)
- setup-ticktalk4.sh (Linux, macOS, WSL)

What the scripts do: they download adb if it is missing, download the pet app (Critters Classic v0.1.0, MIT, https://github.com/Desvelao/critters/releases/tag/v0.1.0) and check its SHA-256 (6c3de0dac68d2d5d44162db8d655ed36051327e519d8f9a300719ace30422dfa), install it, disable the stock launcher, and set the pet app as the HOME activity.

Overrides (optional): PKG and ACT for bash, or -PackageName and -ActivityName for PowerShell, force a package or activity. APK or -ApkPath uses a local APK.

Status: not yet tested on a physical TickTalk 4. The HOME-activity commands may behave differently on this firmware.
