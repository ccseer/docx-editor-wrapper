$ErrorActionPreference = "Stop"

$viewerDir = Join-Path $PSScriptRoot "docx-viewer"
$packageJson = Join-Path $viewerDir "package.json"

if (-not (Test-Path -LiteralPath $packageJson)) {
    Write-Error "package.json not found at $packageJson"
    exit 1
}

$node = Get-Command "node" -ErrorAction SilentlyContinue
if (-not $node) {
    Write-Error "Node.js is required but not found in PATH"
    exit 2
}

Write-Output "Installing runtime dependencies in $viewerDir ..."
$npm = Join-Path (Split-Path $node.Source -Parent) "npm.cmd"
& $npm install --prefix $viewerDir
$code = $LASTEXITCODE

if ($code -ne 0) {
    Write-Error "npm install failed with exit code $code"
    exit 3
}

Write-Output "Runtime setup complete."
exit 0
