# ticktalk4-tamagotchi-kiosk

Sets a TickTalk 4 kids' watch up as a dedicated virtual pet device. No git needed.

## Windows: 4 steps
1. On this page, click the green Code button, then Download ZIP.
2. In your Downloads folder, right-click the downloaded ticktalk4-tamagotchi-kiosk-main.zip and choose Extract All, then Extract.
3. Open the extracted ticktalk4-tamagotchi-kiosk-main folder and double-click run.bat.
4. Follow the messages in the black window. It stays open at the end, so press a key to close it.

## Linux or macOS: 3 steps
1. On this page, click the green Code button, then Download ZIP.
2. Unzip the file, for example: unzip ticktalk4-tamagotchi-kiosk-main.zip
3. In a terminal, go into the folder and run: cd ticktalk4-tamagotchi-kiosk-main && bash run.sh

## Before you run it, on the watch
1. Settings > About > tap Build number 7 times to turn on Developer options.
2. In Developer options, turn on USB debugging.
3. Plug the watch into the computer with a USB cable.
4. Tap Allow on the "Allow USB debugging?" prompt.

## What the script does
- Downloads adb (Android's connection tool) if your computer doesn't have it.
- Downloads the pet app, Critters Classic v0.1.0 (MIT licensed), from https://github.com/Desvelao/critters/releases/tag/v0.1.0 and checks its SHA-256 before using it.
- Installs the pet app on the watch, turns off the stock launcher, and sets the pet app as the home screen.

## Undo or reset
Re-run run.bat or run.sh after a factory reset, since the watch clears these settings.

## Status
Not yet tested on a physical TickTalk 4. Critters is a phone app, so check that it fits the watch's screen. Details are in ticktalk4/README.md.
