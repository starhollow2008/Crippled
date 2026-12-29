$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

$bloodBin = Join-Path $env:LOCALAPPDATA 'Programs\Blood\bin'
if (-not (Get-Command blood -ErrorAction SilentlyContinue) -and (Test-Path (Join-Path $bloodBin 'blood.exe'))) {
    $env:Path = "$bloodBin;$env:Path"
}

if (-not $env:BLOOD_PKG_OFFICIAL_REPO) {
    $localRepo = Join-Path $env:USERPROFILE 'tools\blood-source'
    if (Test-Path $localRepo) {
        $env:BLOOD_PKG_OFFICIAL_REPO = $localRepo
    }
}

if (-not (Get-Command blood -ErrorAction SilentlyContinue)) {
    throw 'Blood was not found. Install Blood 0.0.26 or add its bin directory to PATH.'
}

if (Test-Path (Join-Path $PSScriptRoot 'stop.ps1')) {
    & (Join-Path $PSScriptRoot 'stop.ps1')
}

New-Item -ItemType Directory -Force -Path (Join-Path $PSScriptRoot 'dist') | Out-Null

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

Write-Host 'Building Explorer Shell...'
blood build explorer_shell.main -o dist\crippled-shell.exe
if ($LASTEXITCODE -ne 0) { throw "Explorer Shell build failed with exit code $LASTEXITCODE" }

Write-Host 'Building desktop UI...'
blood build explorer_desktop.main -o dist\crippled-desktop.exe
if ($LASTEXITCODE -ne 0) { throw "Desktop build failed with exit code $LASTEXITCODE" }

Write-Host 'Packaging brand assets...'
$brandingSource = Join-Path $PSScriptRoot 'assets\branding'
$brandingOutput = Join-Path $PSScriptRoot 'dist\branding'
if (-not (Test-Path -LiteralPath $brandingSource -PathType Container)) {
    throw "Brand assets were not found: $brandingSource"
}
New-Item -ItemType Directory -Force -Path $brandingOutput | Out-Null
Get-ChildItem -LiteralPath $brandingSource -File | Copy-Item -Destination $brandingOutput -Force

Write-Host 'Build complete. Executables and branding assets are in dist\. Run .\run.ps1 to launch Crippled.'
