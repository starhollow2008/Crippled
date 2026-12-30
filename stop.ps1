$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

$dist = Join-Path $PSScriptRoot 'dist'
$targets = @{
    'crippled-shell.exe' = Join-Path $dist 'crippled-shell.exe'
    'crippled-shell-service.exe' = Join-Path $env:LOCALAPPDATA 'Crippled\crippled-shell.exe'
    'crippled-desktop.exe' = Join-Path $dist 'crippled-desktop.exe'
    'crippled.exe' = Join-Path $dist 'crippled.exe'
}

Get-CimInstance Win32_Process | Where-Object { $targets.ContainsKey($_.Name) -or ($_.Name -eq 'crippled-shell.exe' -and [string]::Equals($_.ExecutablePath, $targets['crippled-shell-service.exe'], [System.StringComparison]::OrdinalIgnoreCase)) } | ForEach-Object {
    $expected = if ($_.ExecutablePath -and [string]::Equals($_.ExecutablePath, $targets['crippled-shell-service.exe'], [System.StringComparison]::OrdinalIgnoreCase)) { $targets['crippled-shell-service.exe'] } else { $targets[$_.Name] }
    if ($_.ExecutablePath -and [string]::Equals($_.ExecutablePath, $expected, [System.StringComparison]::OrdinalIgnoreCase)) {
        Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
        Write-Host "Stopped $($_.Name) (PID $($_.ProcessId))."
    }
}
