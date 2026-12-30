# setup-ticktalk4.ps1 - Zero-argument setup: turns a TickTalk 4 watch into a dedicated pet kiosk over ADB (Windows).
# Pet app: Critters Classic v0.1.0 (MIT, Desvelao/critters), downloaded from its GitHub release and SHA-256 verified.
# Run with no arguments: powershell -ExecutionPolicy Bypass -File .\setup-ticktalk4.ps1
param(
  [string]$ApkUrl = "https://github.com/Desvelao/critters/releases/download/v0.1.0/critters-classic-0.1.0-5f2038b.apk",
  [string]$ApkSha256 = "6c3de0dac68d2d5d44162db8d655ed36051327e519d8f9a300719ace30422dfa",
  [string]$ApkPath = (Join-Path $PSScriptRoot "apk\kiosk.apk"),
  [string]$PackageName = "",
  [string]$ActivityName = "",
  [string]$AdbPath = ""
)
$ErrorActionPreference = "Stop"
$ToolsDir = Join-Path $PSScriptRoot "platform-tools"

function Get-Adb {
  if ($AdbPath) { return $AdbPath }
  $local = Join-Path $ToolsDir "adb.exe"
  if (Test-Path $local) { return $local }
  $cmd = Get-Command adb -ErrorAction SilentlyContinue
  if ($cmd) { return $cmd.Source }
  Write-Host "adb not found. Downloading Google platform-tools (portable)..."
  $zip = Join-Path $PSScriptRoot "platform-tools.zip"
  Invoke-WebRequest -Uri "https://dl.google.com/android/repository/platform-tools-latest-windows.zip" -OutFile $zip
  Expand-Archive -Path $zip -DestinationPath $PSScriptRoot -Force
  Remove-Item $zip
  return $local
}
$adb = Get-Adb

# adb writes normal status lines (for example "* daemon not running; starting now") to stderr.
# Under Stop, PowerShell turns those into NativeCommandError, so this wrapper runs adb with Continue,
# merges stderr into plain text, and checks results by output instead of by error records.
function Adb {
  $prev = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  try {
    & $adb @args 2>&1 | ForEach-Object { "$_" }
  } finally {
    $ErrorActionPreference = $prev
  }
}

if (-not (Test-Path $ApkPath)) {
  Write-Host "Downloading pet app (Critters Classic v0.1.0)..."
  New-Item -ItemType Directory -Force -Path (Split-Path $ApkPath) | Out-Null
  Invoke-WebRequest -Uri $ApkUrl -OutFile $ApkPath
}
$got = (Get-FileHash -Algorithm SHA256 $ApkPath).Hash.ToLower()
if ($got -ne $ApkSha256) { throw "Checksum mismatch for $ApkPath (got $got). Delete it and re-run." }

Write-Host "Starting adb server..."
Adb start-server | Out-Null

Write-Host "Waiting for TickTalk 4 (USB debugging on, accept the prompt on the watch)..."
$state = ""
for ($i = 0; $i -lt 60; $i++) {
  $state = (Adb get-state) | Out-String
  if ($state.Trim() -eq "device") { break }
  Start-Sleep -Seconds 2
}
if ($state.Trim() -ne "device") { throw "No authorized ADB device found. Check the cable and accept the debugging prompt." }

$homeBefore = (Adb shell "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME") | Out-String
$oldLauncher = (($homeBefore -split "`n") | Where-Object { $_ -match "/" } | Select-Object -Last 1)
$oldPkg = if ($oldLauncher) { ($oldLauncher.Trim() -split "/")[0] } else { "" }
$before = (Adb shell "pm list packages -3") | Out-String

Write-Host "Installing pet app..."
$out = (Adb install -r $ApkPath) | Out-String
if ($out -notmatch "Success") { throw "Install failed: $out" }

if (-not $PackageName) {
  $after = (Adb shell "pm list packages -3") | Out-String
  $new = ($after -split "`n") | ForEach-Object { $_.Trim() -replace "^package:", "" } | Where-Object { $_ -and ($before -notmatch [regex]::Escape($_)) }
  $PackageName = @($new)[0]
  if (-not $PackageName) { throw "Could not detect the package name. Re-run with -PackageName." }
}
Write-Host "Package: $PackageName"

if (-not $ActivityName) {
  $launch = (Adb shell "cmd package resolve-activity --brief -c android.intent.category.LAUNCHER $PackageName") | Out-String
  $comp = (($launch -split "`n") | Where-Object { $_ -match "/" } | Select-Object -Last 1)
  if (-not $comp) { throw "Could not detect the launcher activity. Re-run with -ActivityName." }
  $ActivityName = $comp.Trim()
}
Write-Host "Launcher activity: $ActivityName"

if ($oldPkg -and $oldPkg -ne $PackageName) {
  Write-Host "Disabling stock launcher: $oldPkg"
  Adb shell "pm disable-user --user 0 $oldPkg" | Out-Null
}

Write-Host "Setting $ActivityName as the kiosk home..."
Adb shell "cmd package set-home-activity $ActivityName" | Out-Null
Adb shell "input keyevent KEYCODE_HOME" | Out-Null
Write-Host "Done. The watch now boots into the pet app. Re-run after a factory reset."
