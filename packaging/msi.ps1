param([string]$Version = '0.1.0')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$stage = Join-Path $root 'dist\msi'
$out = Join-Path $root 'dist\release'
if (Test-Path $stage) { Remove-Item $stage -Recurse -Force }
New-Item -ItemType Directory -Force "$stage\files\assets", "$stage\files\branding", $out | Out-Null

$desktop = @('dist\crippled.exe', 'dist\crippled-desktop.exe') | ForEach-Object { Join-Path $root $_ } | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $desktop) { throw 'Build the app first.' }
Copy-Item $desktop "$stage\crippled.exe"
Copy-Item "$root\dist\crippled-shell.exe" "$stage\files"
Copy-Item "$root\dist\*.dll" "$stage\files" -ErrorAction SilentlyContinue
Copy-Item "$root\assets\icons" "$stage\files\assets" -Recurse
Copy-Item "$root\assets\branding\*" "$stage\files\branding"

# Mark the desktop exe as a GUI program so no console window opens.
$bytes = [IO.File]::ReadAllBytes("$stage\crippled.exe")
$pe = [BitConverter]::ToInt32($bytes, 0x3C)
[BitConverter]::GetBytes([uint16]2).CopyTo($bytes, $pe + 24 + 68)
[IO.File]::WriteAllBytes("$stage\crippled.exe", $bytes)

if (-not (Get-Command wix -ErrorAction SilentlyContinue)) {
    dotnet tool install --global wix --version 5.0.2
    $env:Path += ";$env:USERPROFILE\.dotnet\tools"
}
wix build "$PSScriptRoot\Crippled.wxs" -arch x64 -d "Version=$Version" -d "Stage=$stage" -o "$out\Crippled-$Version-x64.msi" -pdbtype none
if ($LASTEXITCODE) { throw 'wix build failed' }
