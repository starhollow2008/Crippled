# Setup: run from the folder holding the .msix and Crippled.cer.
$ErrorActionPreference = 'Stop'
$admin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole('Administrators')
if (-not $admin) {
    Start-Process powershell -Verb RunAs -ArgumentList '-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "`"$PSCommandPath`""
    return
}
Import-Certificate -FilePath "$PSScriptRoot\Crippled.cer" -CertStoreLocation Cert:\LocalMachine\TrustedPeople | Out-Null
$package = Get-ChildItem "$PSScriptRoot\*.msix" | Sort-Object LastWriteTime | Select-Object -Last 1
Add-AppxPackage -Path $package.FullName
Write-Host 'Crippled is installed. Find it in the Start menu.'
