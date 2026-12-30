$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$desktopExe = Join-Path $PSScriptRoot 'dist\crippled.exe'
if (-not (Test-Path $desktopExe)) { throw 'Build artifacts are missing. Run .\build.ps1 first.' }
# The desktop process starts and detaches the hidden shell service itself.
Start-Process -FilePath $desktopExe -Wait
