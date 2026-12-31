param([string]$Version = '0.1.0.0')
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot
$stage = Join-Path $root 'dist\msix'
$out = Join-Path $root 'dist\release'
New-Item -ItemType Directory -Force "$stage\logos", "$stage\assets", "$stage\branding", $out | Out-Null

$desktop = @('dist\crippled.exe', 'dist\crippled-desktop.exe') | ForEach-Object { Join-Path $root $_ } | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $desktop) { throw 'Build the app first.' }
Copy-Item $desktop "$stage\crippled.exe" -Force
Copy-Item "$root\dist\crippled-shell.exe" $stage -Force
Copy-Item "$root\dist\*.dll" $stage -ErrorAction SilentlyContinue
Copy-Item "$root\assets\icons" "$stage\assets" -Recurse -Force
Copy-Item "$root\assets\branding\*" "$stage\branding" -Force

# Mark the desktop exe as a GUI program so no console window opens.
$bytes = [IO.File]::ReadAllBytes("$stage\crippled.exe")
$pe = [BitConverter]::ToInt32($bytes, 0x3C)
[BitConverter]::GetBytes([uint16]2).CopyTo($bytes, $pe + 24 + 68)
[IO.File]::WriteAllBytes("$stage\crippled.exe", $bytes)

Add-Type -AssemblyName System.Drawing
$source = [Drawing.Image]::FromFile("$root\assets\branding\icon.png")
foreach ($logo in @{ store = 50; medium = 150; small = 44 }.GetEnumerator()) {
    $bitmap = [Drawing.Bitmap]::new($source, $logo.Value, $logo.Value)
    $bitmap.Save("$stage\logos\$($logo.Key).png")
    $bitmap.Dispose()
}
$source.Dispose()
(Get-Content "$PSScriptRoot\AppxManifest.xml" -Raw).Replace('@VERSION@', $Version) | Set-Content "$stage\AppxManifest.xml" -Encoding UTF8

$sdk = Get-ChildItem "${env:ProgramFiles(x86)}\Windows Kits\10\bin\*\x64\makeappx.exe" | Sort-Object FullName | Select-Object -Last 1
if (-not $sdk) { throw 'Install the Windows 10/11 SDK (makeappx.exe).' }
$msix = "$out\Crippled-$Version-x64.msix"
& $sdk.FullName pack /o /d $stage /p $msix
if ($LASTEXITCODE) { throw 'makeappx failed' }

# Self-signed certificate: the installer asks the user to trust its public half.
$cert = New-SelfSignedCertificate -Type CodeSigningCert -Subject 'CN=Crippled' -CertStoreLocation Cert:\CurrentUser\My
& (Join-Path $sdk.DirectoryName 'signtool.exe') sign /fd SHA256 /sha1 $cert.Thumbprint $msix
if ($LASTEXITCODE) { throw 'signtool failed' }
Export-Certificate -Cert $cert -FilePath "$out\Crippled.cer" | Out-Null
Remove-Item "Cert:\CurrentUser\My\$($cert.Thumbprint)"
Copy-Item "$PSScriptRoot\Install.ps1" $out -Force
