param([string]$Godot = "godot")
$ErrorActionPreference = "Stop"
Set-Location (Join-Path $PSScriptRoot "..")
function Invoke-EchoesCheck([string[]]$Options) {
  $output = & $Godot --headless --path . @Options 2>&1
  $code = $LASTEXITCODE
  $output | Out-Host
  if ($code -ne 0 -or ($output -match 'ERROR:')) {
    throw "Godot check failed for $Options"
  }
}
Invoke-EchoesCheck -Options @("--editor", "--import", "--quit")
foreach ($test in Get-ChildItem -Path tests -Filter "test_*.gd" -File | Sort-Object Name) {
  Write-Host "Running $($test.Name)"
  $flags = @()
  if ($test.Name -eq "test_road_loop.gd") { $flags += @("--fixed-fps","30") }
  Invoke-EchoesCheck -Options ($flags + @("--script","res://tests/$($test.Name)"))
}
Invoke-EchoesCheck -Options @("--quit-after","120")
