# Run with pwsh -File tool/check_android_release.ps1 [-Apk path/to/app.apk]
# This inspects one local APK. It never installs or launches the app.
[CmdletBinding()]
param(
    [string]$Apk = (Join-Path $PSScriptRoot '../build/app/outputs/flutter-apk/app-release.apk'),
    [string]$SdkRoot = $env:ANDROID_HOME
)

$ErrorActionPreference = 'Stop'
if (!$SdkRoot) { $SdkRoot = $env:ANDROID_SDK_ROOT }
if (!$SdkRoot) { $SdkRoot = Join-Path $env:LOCALAPPDATA 'Android/Sdk' }
$tools = Get-ChildItem (Join-Path $SdkRoot 'build-tools') -Directory |
    Where-Object { $_.Name -match '^\d+\.\d+\.\d+$' } |
    Sort-Object { [version]$_.Name } -Descending | Select-Object -First 1
if (!$tools) { throw 'Install Android SDK Build Tools or provide -SdkRoot.' }
$aapt = Join-Path $tools.FullName 'aapt2.exe'
$signer = Join-Path $tools.FullName 'apksigner.bat'
$Apk = (Resolve-Path -LiteralPath $Apk).Path
$problems = [System.Collections.Generic.List[string]]::new()

function Get-ApkDump([string]$Kind, [string]$Resource) {
    $options = @('dump', $Kind)
    if ($Resource) { $options += @('--file', $Resource) }
    $lines = & $aapt @options $Apk
    if ($LASTEXITCODE -ne 0) { throw "aapt2 failed to read $Kind $Resource" }
    $lines
}

"APK SHA-256 $((Get-FileHash -Algorithm SHA256 -LiteralPath $Apk).Hash)"
$signature = & $signer verify --print-certs $Apk
if ($LASTEXITCODE -ne 0) { throw 'APK signature verification failed.' }
$signature -match 'certificate SHA-256 digest'
if ($signature -match 'certificate DN:.*CN=Android Debug') {
    Write-Warning 'Android debug signing certificate detected. Use only for local QA.'
}

$info = Get-ApkDump badging
$info -match '^(package|minSdkVersion|targetSdkVersion|uses-permission.*|native-code):'
$appId = 'com.thestreets1412.after_the_click'
if (!($info -match "^package: name='$([regex]::Escape($appId))'")) {
    $problems.Add('Unexpected application ID.')
}
$required = @('android.permission.CAMERA', 'android.permission.POST_NOTIFICATIONS',
    'android.permission.RECEIVE_BOOT_COMPLETED')
$allowed = $required + "$appId.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION" + @(
    'android.permission.BLUETOOTH','android.permission.BLUETOOTH_ADMIN','android.permission.ACCESS_FINE_LOCATION','android.permission.ACCESS_COARSE_LOCATION',
    'android.permission.BLUETOOTH_SCAN','android.permission.BLUETOOTH_ADVERTISE','android.permission.BLUETOOTH_CONNECT')
if ((($info -match '^uses-permission') -match 'android.permission.ACCESS_(FINE|COARSE)_LOCATION') -notmatch "maxSdkVersion='30'") {
    $problems.Add('Legacy BLE scan location permission must be capped at API 30')
}
$permissions = foreach ($line in ($info -match '^uses-permission')) {
    if ($line -notmatch "name='([^']+)'") { throw "Unrecognized permission entry $line" }
    $Matches[1]
}
foreach ($name in $permissions) {
    if ($name -cnotin $allowed) { $problems.Add("Unexpected permission $name") }
}
foreach ($name in $required) {
    if ($name -cnotin $permissions) { $problems.Add("Missing permission $name") }
}

$manifest = Get-ApkDump xmltree AndroidManifest.xml
if (($manifest -match ':debuggable\(') -and !($manifest -match ':debuggable\(\w+\)=false$')) {
    $problems.Add('APK is debuggable or uses an unresolved debuggable value.')
}
foreach ($flag in 'allowBackup', 'fullBackupContent') {
    if (!($manifest -match ":${flag}\(\w+\)=false$")) { $problems.Add("Expected $flag=false") }
}

# Resolve the actual manifest reference even when resource paths are shortened.
$reference = $manifest -match ':dataExtractionRules\(' | Select-Object -First 1
if ("$reference" -notmatch '=@(0x[0-9a-f]+)$') { throw 'Missing backup rules reference.' }
$resourceId = $Matches[1]
$resources = Get-ApkDump resources
$paths = foreach ($line in $resources) {
    if ($line -match '^\s*resource (0x[0-9a-f]+) ') { $selected = $Matches[1] -eq $resourceId }
    if ($selected -and $line -match '\(file\) (\S+) type=XML') { $Matches[1] }
}
if (!$paths) { throw "Cannot resolve backup rules $resourceId" }
foreach ($path in $paths) {
    $exclusions = @{}
    $section = $null
    $domain = $null
    foreach ($line in (Get-ApkDump xmltree $path)) {
        if ($line -match 'E: (cloud-backup|device-transfer)\b') { $section = $Matches[1] }
        if ($line -match 'E: (\S+)') {
            $exclude = $Matches[1] -eq 'exclude'
            $domain = $null
        }
        if ($exclude -and $line -match 'A: domain="([^"]+)"') { $domain = $Matches[1] }
        if ($exclude -and $domain -and $line -match 'A: path="\."') {
            $exclusions["$section/$domain"] = $true
        }
    }
    foreach ($mode in 'cloud-backup', 'device-transfer') {
        foreach ($area in 'root', 'file', 'database', 'sharedpref', 'external') {
            if (!$exclusions["$mode/$area"]) { $problems.Add("Missing $mode/$area exclusion in $path") }
        }
    }
    "Inspected backup rules $path"
}

Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($Apk)
try {
    $abis = $archive.Entries.FullName -match '^lib/[^/]+/libflutter\.so$'
    if (!$abis) { $problems.Add('Missing Flutter libraries.') }
    foreach ($entry in $abis) {
        $abi = $entry.Split('/')[1]
        foreach ($library in 'libsqlite3.so', 'libapp.so') {
            if (!$archive.GetEntry("lib/$abi/$library").Length) { $problems.Add("Missing $library for $abi") }
        }
    }
} finally {
    $archive.Dispose()
}

'Static artifact checks only. Test network traffic, runtime file handling, backup and restore on devices.'
if ($problems.Count) { throw ($problems -join [Environment]::NewLine) }
'PASS Android APK static checks'
