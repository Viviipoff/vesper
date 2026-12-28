# Restore the engine that ships with the Windows build from the local archive.
$ErrorActionPreference = 'Stop'
$archive = Join-Path $PSScriptRoot 'work\gd.zip'
$target = Join-Path $PSScriptRoot 'outputs\Godot'
$expected = 'A7E86C1DCBF8A1846F5F26C3D35A2BDD222459B5FC74C52F13F4422941E38001'
if ((Get-FileHash -LiteralPath $archive -Algorithm SHA256).Hash -ne $expected) {
    throw 'Godot archive integrity check failed.'
}
Expand-Archive -LiteralPath $archive -DestinationPath $target -Force
Write-Output 'Godot 4.8 ready. Open outputs\Play Vesper.cmd.'
