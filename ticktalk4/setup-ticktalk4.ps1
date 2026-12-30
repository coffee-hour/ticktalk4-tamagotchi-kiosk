# setup-ticktalk4.ps1 - Turns a TickTalk 4 watch into a dedicated Tamagotchi kiosk over ADB (Windows).
# Usage: .\setup-ticktalk4.ps1 -ApkPath "C:\path\tamagotchi.apk" -PackageName "com.example.tamagotchi" -ActivityName "com.example.tamagotchi/.MainActivity"
param(
  [Parameter(Mandatory=$true)][string]$ApkPath,
  [Parameter(Mandatory=$true)][string]$PackageName,
  [Parameter(Mandatory=$true)][string]$ActivityName,
  [string]$AdbPath = "adb"
)
$ErrorActionPreference = "Stop"

function Run-Adb { param([Parameter(ValueFromRemainingArguments=$true)]$Args_) & $AdbPath @Args_ }

if (-not (Get-Command $AdbPath -ErrorAction SilentlyContinue)) {
  throw "adb not found. Install Android platform-tools and add it to PATH (or pass -AdbPath)."
}
if (-not (Test-Path $ApkPath)) { throw "APK not found at $ApkPath" }

Write-Host "Waiting for TickTalk 4 over ADB (enable Developer options and USB debugging on the watch)..."
Run-Adb start-server | Out-Null
$state = ""
for ($i = 0; $i -lt 60; $i++) {
  $state = (Run-Adb get-state 2>$null)
  if ($state -eq "device") { break }
  Start-Sleep -Seconds 2
}
if ($state -ne "device") { throw "No authorized ADB device found. Check the USB connection and accept the debugging prompt on the watch." }
Write-Host "Device connected."

Write-Host "Installing $ApkPath ..."
$out = Run-Adb install -r $ApkPath 2>&1
if ($out -notmatch "Success") { throw "Install failed: $out" }
Write-Host "Installed."

$oldHome = (Run-Adb shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME" 2>$null) | Select-String "/" | Select-Object -Last 1
$oldPkg = if ($oldHome) { ($oldHome.ToString().Trim() -split "/")[0] } else { "" }
if ($oldPkg -and $oldPkg -ne $PackageName) {
  Write-Host "Disabling default launcher: $oldPkg"
  Run-Adb shell "pm disable-user --user 0 $oldPkg" | Out-Null
} else {
  Write-Host "No separate launcher package detected to disable."
}

Write-Host "Setting $ActivityName as home activity..."
Run-Adb shell "cmd package set-home-activity $ActivityName" | Out-Null

$check = (Run-Adb shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME" 2>$null) | Out-String
Write-Host "Resolved HOME activity:"
Write-Host $check
Run-Adb shell "input keyevent KEYCODE_HOME" | Out-Null
Write-Host "Done. Re-run this script after a factory reset."
