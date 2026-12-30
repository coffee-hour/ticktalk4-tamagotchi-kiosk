# setup-ticktalk4.ps1 - Universal Android / Wear OS / TickTalk kiosk setup over ADB (USB or Wi-Fi). Run with no arguments.
# Optional: -Connect HOST[:PORT]  -PairAddress HOST:PORT -PairCode CODE  -Serial SERIAL
param(
  [string]$ApkUrl = "https://github.com/Desvelao/critters/releases/download/v0.1.0/critters-classic-0.1.0-5f2038b.apk",
  [string]$ApkSha256 = "6c3de0dac68d2d5d44162db8d655ed36051327e519d8f9a300719ace30422dfa",
  [string]$ApkPath = (Join-Path $PSScriptRoot "apk\kiosk.apk"),
  [string]$PackageName = "",
  [string]$ActivityName = "",
  [string]$AdbPath = "",
  [string]$Connect = "",
  [string]$PairAddress = "",
  [string]$PairCode = "",
  [string]$Serial = ""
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

# adb writes status lines to stderr, which Stop turns into NativeCommandError. Run adb with Continue and merge output as text.
function Adb {
  $prev = $ErrorActionPreference
  $ErrorActionPreference = "Continue"
  try { & $adb @args 2>&1 | ForEach-Object { "$_" } } finally { $ErrorActionPreference = $prev }
}
function Ash { Adb -s $Serial shell @args | ForEach-Object { "$_".Trim() } }

function Get-CurrentHome {
  $m = Ash "cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME" | Where-Object { $_ -match "/" } | Select-Object -Last 1
  if ($m) { return ($m -split "/")[0] } else { return "" }
}
function Get-HomeApps {
  $list = @(Get-CurrentHome)
  $list += @(Ash "cmd package query-activities --brief -a android.intent.action.MAIN -c android.intent.category.HOME" | Where-Object { $_ -match "/" } | ForEach-Object { ($_ -split "/")[0] })
  return @($list | Where-Object { $_ } | Select-Object -Unique)
}
function Get-Devices {
  @(Adb devices | ForEach-Object { $p = ("$_").Trim() -split "\s+"; if ($p.Count -ge 2 -and $p[1] -eq "device") { $p[0] } })
}

if (-not (Test-Path $ApkPath)) {
  Write-Host "Downloading pet app (Critters Classic v0.1.0)..."
  New-Item -ItemType Directory -Force -Path (Split-Path $ApkPath) | Out-Null
  Invoke-WebRequest -Uri $ApkUrl -OutFile $ApkPath
}
$got = (Get-FileHash -Algorithm SHA256 $ApkPath).Hash.ToLower()
if ($got -ne $ApkSha256) { throw "Checksum mismatch for $ApkPath (got $got). Delete it and re-run." }

Adb start-server | Out-Null

# Ask for a watch IP up front, unless an address or serial was already given on the command line.
if (-not $Serial -and -not $Connect -and -not $PairAddress) {
  $addr = Read-Host "Enter watch IP address (e.g. 192.168.4.231) or press Enter to wait for USB"
  if ($addr -and $addr.Trim()) { $Connect = $addr.Trim() }
}

if ($PairAddress) { Write-Host "Pairing with $PairAddress..."; Adb pair $PairAddress $PairCode | Out-Null }
if ($Connect) {
  if ($Connect -notmatch ":") { $Connect = "$($Connect):5555" }
  Write-Host "Connecting to $Connect over Wi-Fi..."
  $r = (Adb connect $Connect) | Out-String
  Write-Host $r.Trim()
  if ($r -notmatch "connected") {
    Write-Warning "adb could not connect to $Connect. Check the IP, that the watch and this computer are on the same Wi-Fi, and that Wireless debugging or adb over network is on. Continuing to look for a USB device."
  }
  if (-not $Serial) { $Serial = $Connect }
}

if (-not $Serial) {
  $devs = @()
  for ($i = 0; $i -lt 60 -and $devs.Count -eq 0; $i++) {
    $devs = Get-Devices
    if ($devs.Count -eq 0) {
      if ($i -eq 0) { Write-Host "Waiting for a USB device. Plug the watch in and accept the debugging prompt on it." }
      Start-Sleep -Seconds 2
    }
  }
  if ($devs.Count -eq 0) { throw "No authorized ADB device found after 2 minutes." }
  if ($devs.Count -gt 1) {
    for ($k = 0; $k -lt $devs.Count; $k++) { Write-Host "  $($k+1)) $($devs[$k])" }
    $n = Read-Host "Several devices found. Choose a number [1]"
    if ($n -notmatch '^\d+$' -or [int]$n -lt 1 -or [int]$n -gt $devs.Count) { $n = 1 }
    $Serial = $devs[[int]$n - 1]
  } else { $Serial = $devs[0] }
}

$brand = (Ash "getprop ro.product.brand") -join ""
$model = (Ash "getprop ro.product.model") -join ""
$osver = (Ash "getprop ro.build.version.release") -join ""
$wear = @(Ash "pm list features" | Where-Object { $_ -match "android.hardware.type.watch" }).Count
$tt = @(Ash "pm list packages" | Where-Object { $_ -match "ticktalk" } | ForEach-Object { $_ -replace "^package:", "" })
Write-Host "Device: $brand $model, Android $osver, serial $Serial"
if ($wear -gt 0) { Write-Host "Type: Wear OS / Android watch" } else { Write-Host "Type: Android device (no watch feature flag; continuing)" }
if ($tt.Count) { Write-Host "TickTalk packages found: $($tt -join ', ')" }

Write-Host "Installing pet app..."
$before = @(Ash "pm list packages -3")
$out = (Adb -s $Serial install -r $ApkPath) | Out-String
if ($out -notmatch "Success") { throw "Install failed: $out" }
if (-not $PackageName) {
  $PackageName = (Ash "pm list packages -3" | ForEach-Object { $_ -replace "^package:", "" } | Where-Object { $_ -match "critters" } | Select-Object -First 1)
}
if (-not $PackageName) {
  $after = @(Ash "pm list packages -3")
  $PackageName = ($after | Where-Object { $before -notcontains $_ } | ForEach-Object { $_ -replace "^package:", "" } | Select-Object -First 1)
}
if (-not $PackageName) { throw "Could not detect the pet package. Re-run with -PackageName." }
if (-not $ActivityName) {
  $ActivityName = (Ash "cmd package resolve-activity --brief -c android.intent.category.LAUNCHER $PackageName" | Where-Object { $_ -match "/" } | Select-Object -Last 1)
}
if (-not $ActivityName) { throw "Could not detect the launcher activity. Re-run with -ActivityName." }
Write-Host "Pet app: $PackageName  activity: $ActivityName"

$cur = Get-CurrentHome
$opts = @(Get-HomeApps | Where-Object { $_ -ne $PackageName })
$stock = if ($opts.Count) { $opts[0] } else { "" }
if ($opts.Count -gt 1) {
  Write-Host "More than one home app is installed (besides the pet app):"
  for ($k = 0; $k -lt $opts.Count; $k++) { $tag = ""; if ($opts[$k] -eq $cur) { $tag = "  (current default)" }; Write-Host "  $($k+1)) $($opts[$k])$tag" }
  $n = Read-Host "Turn off which one? [1]"
  if ($n -notmatch '^\d+$' -or [int]$n -lt 1 -or [int]$n -gt $opts.Count) { $n = 1 }
  $stock = $opts[[int]$n - 1]
}
if ($stock) {
  Write-Host "Turning off stock home app: $stock"
  $r = (Ash "pm disable-user --user 0 $stock") -join " "
  if ($r -notmatch "disabled") { Write-Warning "Could not disable ${stock}: $r" }
}

Write-Host "Setting $ActivityName as the kiosk home..."
Ash "cmd package set-home-activity $ActivityName" | Out-Null
Ash "input keyevent KEYCODE_HOME" | Out-Null
$now = Get-CurrentHome
if ($now -eq $PackageName) { Write-Host "Done: $PackageName is the home app." } else { Write-Warning "Home app reports '$now', expected $PackageName. Some firmware ignores set-home-activity. Reboot the watch and check; re-run if needed." }
Write-Host "Re-run after a factory reset."
