param([string]$Godot = "godot")
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
New-Item -ItemType Directory -Force build | Out-Null
& $Godot --headless --path . --editor --import --quit
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
& $Godot --headless --path . --export-release "Windows Desktop" build/EchoesOfTomorrow.exe
exit $LASTEXITCODE
