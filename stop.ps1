$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot

$dist = Join-Path $PSScriptRoot 'dist'
$targets = @{
    'crippled-shell.exe' = Join-Path $dist 'crippled-shell.exe'
    'crippled-desktop.exe' = Join-Path $dist 'crippled-desktop.exe'
}

Get-CimInstance Win32_Process | Where-Object { $targets.ContainsKey($_.Name) } | ForEach-Object {
    $expected = $targets[$_.Name]
    if ($_.ExecutablePath -and [string]::Equals($_.ExecutablePath, $expected, [System.StringComparison]::OrdinalIgnoreCase)) {
        Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue
        Write-Host "Stopped $($_.Name) (PID $($_.ProcessId))."
    }
}
