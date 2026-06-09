$ErrorActionPreference = "Stop"

$pluginRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$scriptPath = Join-Path $pluginRoot "convert.ps1"
$makeSample = Join-Path $pluginRoot "runtime\make-sample-docx.ps1"
$sampleInput = Join-Path $pluginRoot "samples\sample.docx"
$outputStem = Join-Path $pluginRoot "out\test-output"
$expectedHtml = "$outputStem.html"

# Generate a real .docx
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $makeSample -OutputPath $sampleInput
if ($LASTEXITCODE -ne 0) {
    throw "Failed to create sample docx"
}

# Clean previous output
Remove-Item -LiteralPath $expectedHtml -ErrorAction SilentlyContinue

# Run the converter
& powershell.exe -NoProfile -ExecutionPolicy Bypass -File $scriptPath --input $sampleInput --output $outputStem
$code = $LASTEXITCODE

if ($code -ne 0) {
    throw "Expected exit code 0, got $code"
}

if (-not (Test-Path -LiteralPath $expectedHtml)) {
    throw "Expected html output not found: $expectedHtml"
}

$content = Get-Content -LiteralPath $expectedHtml -Raw
$size = $content.Length

if ($size -eq 0) {
    throw "Output HTML is empty"
}

# Verify this is not a stub output
if ($content -match "DOCX plugin stub output") {
    throw "Output contains stub placeholder instead of real content"
}

if ($content -notmatch "docx\.renderAsync") {
    throw "Output HTML does not contain docx-preview render call"
}

if ($content -match [regex]::Escape($sampleInput)) {
    throw "Output HTML still references the source DOCX path"
}

if ($content -match "fetch\s*\(") {
    throw "Output HTML still fetches the source DOCX at runtime"
}

if ($content -notmatch 'const sourceDocxBase64 = "') {
    throw "Output HTML does not embed DOCX data as base64"
}

if ($content -notmatch "docx-preview") {
    throw "Output HTML does not reference docx-preview runtime"
}

if ($content -notmatch "jszip(\.min)?\.js") {
    throw "Output HTML does not reference JSZip runtime"
}

if ($content -notmatch "renderComments:\s*true") {
    throw "Output HTML does not enable comment rendering"
}

if ($content -notmatch "renderChanges:\s*true") {
    throw "Output HTML does not enable tracked changes rendering"
}

Write-Output "PASS: viewer shell HTML generated"
Write-Output "  Output: $expectedHtml"
Write-Output "  Size:   $size bytes"

# Show first 200 chars as a preview
$preview = $content.Substring(0, [Math]::Min(200, $content.Length))
Write-Output "  Preview: $preview"
