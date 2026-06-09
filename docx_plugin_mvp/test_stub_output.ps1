Write-Output "Note: test_stub_output.ps1 is superseded by test_real_output.ps1"
Write-Output "Running test_real_output.ps1 instead..."
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "test_real_output.ps1")
