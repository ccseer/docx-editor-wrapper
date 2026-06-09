$pluginRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$scriptPath = Join-Path $pluginRoot "convert.ps1"
$makeSample = Join-Path $pluginRoot "runtime\make-sample-docx.ps1"
$sampleInput = Join-Path $pluginRoot "samples\sample.docx"
$outputStem = Join-Path $pluginRoot "out\hash"

# Generate a real .docx
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $makeSample -OutputPath $sampleInput
if ($LASTEXITCODE -ne 0) {
    throw "Failed to create sample docx"
}

Remove-Item -LiteralPath "$outputStem.html" -ErrorAction SilentlyContinue

& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $scriptPath --input $sampleInput --output $outputStem
$code = $LASTEXITCODE

if ($code -ne 0) {
    throw "Expected exit code 0, got $code"
}

if (-not (Test-Path -LiteralPath "$outputStem.html")) {
    throw "Expected html output not found"
}

Write-Output "PASS: launcher accepted --input and --output, exit code 0"
