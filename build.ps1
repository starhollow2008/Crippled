$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

$bloodBin = Join-Path $env:LOCALAPPDATA 'Programs\Blood\bin'
if (-not (Get-Command blood -ErrorAction SilentlyContinue) -and (Test-Path (Join-Path $bloodBin 'blood.exe'))) {
    $env:Path = "$bloodBin;$env:Path"
}
if (-not $env:BLOOD_PKG_OFFICIAL_REPO) {
    $localRepo = Join-Path $env:USERPROFILE 'tools\blood-source'
    if (Test-Path $localRepo) { $env:BLOOD_PKG_OFFICIAL_REPO = $localRepo }
}
if (-not (Get-Command blood -ErrorAction SilentlyContinue)) {
    throw 'Blood was not found. Install Blood or add its bin directory to PATH.'
}
if (Test-Path (Join-Path $PSScriptRoot 'stop.ps1')) { & (Join-Path $PSScriptRoot 'stop.ps1') }
New-Item -ItemType Directory -Force -Path (Join-Path $PSScriptRoot 'dist\branding') | Out-Null

# The Windows executable icon is a packaged resource, so choose the variant
# from the user's saved appearance preferences at build time.
$appearanceMode = 'dark'
$iconTransparent = $true
$settingsPath = Join-Path $env:LOCALAPPDATA 'Crippled\settings.txt'
if (Test-Path -LiteralPath $settingsPath) {
    foreach ($line in Get-Content -LiteralPath $settingsPath -Encoding UTF8) {
        if ($line -match '^appearance_mode=(light|dark|true_black)$') { $appearanceMode = $Matches[1] }
        if ($line -match '^icon_transparent=(true|false)$') { $iconTransparent = $Matches[1] -eq 'true' }
    }
}
$iconVariant = switch ($appearanceMode) {
    'light' { 'dawn' }
    'true_black' { 'noon' }
    default { 'dusk' }
}
$iconSuffix = if ($iconTransparent) { '-transparent' } else { '' }
$iconPath = Join-Path $PSScriptRoot "assets\branding\icon-$iconVariant$iconSuffix.ico"
if (-not (Test-Path -LiteralPath $iconPath)) { throw "Missing packaged icon variant: $iconPath" }

Write-Host 'Resolving Blood packages...'
blood pkg lock
if ($LASTEXITCODE -ne 0) { throw "blood pkg lock failed with exit code $LASTEXITCODE" }
blood pkg fetch
if ($LASTEXITCODE -ne 0) { throw "blood pkg fetch failed with exit code $LASTEXITCODE" }
Write-Host 'Checking and testing workspace...'
blood check
if ($LASTEXITCODE -ne 0) { throw "blood check failed with exit code $LASTEXITCODE" }
blood test
if ($LASTEXITCODE -ne 0) { throw "blood test failed with exit code $LASTEXITCODE" }

Add-Type -Namespace Win32 -Name Res -MemberDefinition @'
[DllImport("kernel32.dll", CharSet=CharSet.Unicode, SetLastError=true)] public static extern IntPtr BeginUpdateResource(string file, bool deleteAll);
[DllImport("kernel32.dll", SetLastError=true)] public static extern bool UpdateResource(IntPtr h, IntPtr type, IntPtr name, ushort lang, byte[] data, uint size);
[DllImport("kernel32.dll", SetLastError=true)] public static extern bool EndUpdateResource(IntPtr h, bool discard);
'@
function Set-ExeIcon($exe, $iconPath) {
    $ico = [IO.File]::ReadAllBytes($iconPath)
    $count = [BitConverter]::ToUInt16($ico, 4)
    $group = [Collections.Generic.List[byte]]::new()
    $group.AddRange([byte[]]$ico[0..5])
    $h = [Win32.Res]::BeginUpdateResource($exe, $false)
    if ($h -eq [IntPtr]::Zero) { throw "Cannot open $exe" }
    for ($i = 0; $i -lt $count; $i++) {
        $entry = 6 + 16 * $i
        $size = [BitConverter]::ToUInt32($ico, $entry + 8)
        $offset = [BitConverter]::ToUInt32($ico, $entry + 12)
        $image = [byte[]]::new($size)
        [Array]::Copy($ico, $offset, $image, 0, $size)
        if (-not [Win32.Res]::UpdateResource($h, [IntPtr]3, [IntPtr]($i + 1), 0, $image, $size)) { throw 'Icon image failed' }
        $group.AddRange([byte[]]$ico[$entry..($entry + 11)])
        $group.AddRange([BitConverter]::GetBytes([uint16]($i + 1)))
    }
    $data = $group.ToArray()
    if (-not [Win32.Res]::UpdateResource($h, [IntPtr]14, [IntPtr]1, 0, $data, $data.Length)) { throw 'Icon group failed' }
    if (-not [Win32.Res]::EndUpdateResource($h, $false)) { throw "Cannot save $exe" }
}

function Set-ExeGuiSubsystem($exe) {
    # Blood currently emits console-subsystem PE files by default. The desktop
    # is a windowed application, so mark its PE optional header as Windows GUI.
    $bytes = [IO.File]::ReadAllBytes($exe)
    if ($bytes.Length -lt 256 -or $bytes[0] -ne 0x4D -or $bytes[1] -ne 0x5A) {
        throw "Not a valid Windows executable: $exe"
    }
    $peOffset = [BitConverter]::ToInt32($bytes, 0x3C)
    if ($peOffset -lt 0 -or $peOffset + 24 + 70 -gt $bytes.Length -or
        $bytes[$peOffset] -ne 0x50 -or $bytes[$peOffset + 1] -ne 0x45) {
        throw "Invalid PE header in $exe"
    }
    $optionalHeader = $peOffset + 24
    $magic = [BitConverter]::ToUInt16($bytes, $optionalHeader)
    if ($magic -notin @(0x10B, 0x20B)) { throw "Unsupported PE optional header in $exe" }
    [BitConverter]::GetBytes([UInt16]2).CopyTo($bytes, $optionalHeader + 68)
    [IO.File]::WriteAllBytes($exe, $bytes)
}

$shellExe = Join-Path $PSScriptRoot 'dist\crippled-shell.exe'
blood build explorer_shell.main -o $shellExe
if ($LASTEXITCODE -ne 0) { throw 'Build of crippled-shell failed. Close the running app and retry.' }
Set-ExeIcon $shellExe $iconPath

# Remove the obsolete implementation-target executable. The visible app is
# shipped only as crippled.exe; the shell service is installed under AppData.
$legacyDesktopExe = Join-Path $PSScriptRoot 'dist\crippled-desktop.exe'
if (Test-Path -LiteralPath $legacyDesktopExe) { Remove-Item -LiteralPath $legacyDesktopExe -Force }

# The visible application has a user-facing executable name. Do not expose the
# implementation target name (crippled-desktop) as a separate Windows app group.
$desktopExe = Join-Path $PSScriptRoot 'dist\crippled.exe'
if (Test-Path -LiteralPath $desktopExe) { Remove-Item -LiteralPath $desktopExe -Force }
blood build explorer_desktop.main -o $desktopExe
if ($LASTEXITCODE -ne 0) { throw 'Build of crippled.exe failed. Close the running app and retry.' }
Set-ExeIcon $desktopExe $iconPath
Set-ExeGuiSubsystem $desktopExe
$serviceDir = Join-Path $env:LOCALAPPDATA 'Crippled'
New-Item -ItemType Directory -Force -Path $serviceDir | Out-Null
Copy-Item -LiteralPath $shellExe -Destination (Join-Path $serviceDir 'crippled-shell.exe') -Force
$installedBranding = Join-Path $serviceDir 'branding'
New-Item -ItemType Directory -Force -Path $installedBranding | Out-Null
Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'assets\branding') -File | ForEach-Object {
    Copy-Item -LiteralPath $_.FullName -Destination (Join-Path $PSScriptRoot 'dist\branding') -Force
    Copy-Item -LiteralPath $_.FullName -Destination $installedBranding -Force
}
New-Item -ItemType Directory -Force -Path (Join-Path $PSScriptRoot 'dist\assets\icons') | Out-Null
Get-ChildItem -LiteralPath (Join-Path $PSScriptRoot 'assets\icons') -Force | Copy-Item -Destination (Join-Path $PSScriptRoot 'dist\assets\icons') -Recurse -Force
Write-Host 'Build complete. Run .\run.ps1'
