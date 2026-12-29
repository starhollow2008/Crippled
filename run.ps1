$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

$dist = Join-Path $PSScriptRoot 'dist'
$shellExe = Join-Path $dist 'crippled-shell.exe'
$desktopExe = Join-Path $dist 'crippled-desktop.exe'
if (-not (Test-Path $shellExe) -or -not (Test-Path $desktopExe)) {
    throw 'Build artifacts are missing. Run .\build.ps1 first.'
}

$healthUrl = 'http://127.0.0.1:47831/api/v1/health'
$ready = $false
try {
    Invoke-RestMethod -Uri $healthUrl -TimeoutSec 2 | Out-Null
    $ready = $true
} catch {
    $ready = $false
}

if (-not $ready) {
    $shell = Start-Process -FilePath $shellExe -PassThru -WindowStyle Hidden `
        -RedirectStandardOutput (Join-Path $dist 'shell.stdout.log') `
        -RedirectStandardError (Join-Path $dist 'shell.stderr.log')

    for ($attempt = 0; $attempt -lt 20; $attempt++) {
        Start-Sleep -Milliseconds 250
        try {
            Invoke-RestMethod -Uri $healthUrl -TimeoutSec 2 | Out-Null
            $ready = $true
            break
        } catch {
            $ready = $false
        }
    }

    if (-not $ready) {
        Stop-Process -Id $shell.Id -Force -ErrorAction SilentlyContinue
        $stderr = Get-Content (Join-Path $dist 'shell.stderr.log') -ErrorAction SilentlyContinue
        throw "Explorer Shell did not become ready. $($stderr -join ' ')"
    }
}

Start-Process -FilePath $desktopExe
