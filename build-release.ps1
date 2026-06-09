$ErrorActionPreference = "Stop"

$root = $PSScriptRoot
$viewerDir = Join-Path $root "docx_plugin_mvp\runtime\docx-viewer"
$binDir = Join-Path $root "bin"

Write-Output "=== docx-editor-wrapper Release Build ==="

# --- Step 1: locate base Node.js ---
$node = (Get-Command "node" -ErrorAction Stop).Source
Write-Output "Base node: $node"

# --- Step 2: copy runtime assets to bin/ ---
Write-Output "Copying runtime assets..."
Remove-Item -Recurse -Force (Join-Path $binDir "runtime") -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path (Join-Path $binDir "runtime") -Force | Out-Null
Copy-Item (Join-Path $viewerDir "node_modules\docx-preview\dist\docx-preview.js") (Join-Path $binDir "runtime\docx-preview.js") -Force
Copy-Item (Join-Path $viewerDir "node_modules\jszip\dist\jszip.min.js") (Join-Path $binDir "runtime\jszip.min.js") -Force
Write-Output "  runtime/docx-preview.js"
Write-Output "  runtime/jszip.min.js"

# --- Step 3: create SEA config ---
$blobPath = Join-Path $viewerDir "convert.blob"
$seaConfig = @{
  "main" = (Resolve-Path (Join-Path $viewerDir "convert.js")).Path
  "output" = $blobPath
  "disableExperimentalSEAWarning" = $true
}
$seaConfigPath = Join-Path $viewerDir "sea-config.json"
$seaConfig | ConvertTo-Json -Compress | Set-Content $seaConfigPath -Encoding UTF8
Write-Output "SEA config: $seaConfigPath"

# --- Step 4: generate the blob ---
Write-Output "Generating SEA blob..."
$env:NODE_OPTIONS = ""
& $node --experimental-sea-config $seaConfigPath
if ($LASTEXITCODE -ne 0) { throw "SEA config failed" }
if (-not (Test-Path $blobPath)) { throw "Blob not generated at $blobPath" }
Write-Output "  blob: $blobPath"

# --- Step 5: copy node.exe as base ---
$exePath = Join-Path $binDir "convert.exe"
Copy-Item $node $exePath -Force
Write-Output "Base exe: $exePath"

# --- Step 6: remove Windows signature (if any) ---
# The signtool method varies; use the Node.js approach

# --- Step 7: inject blob via postject ---
Write-Output "Injecting blob..."
$postject = Join-Path $viewerDir "node_modules\.bin\postject.cmd"
if (-not (Test-Path $postject)) {
  # fallback: npx
  $postject = "npx"
}
& $node (Join-Path $viewerDir "node_modules\postject\dist\cli.js") $exePath NODE_SEA_BLOB $blobPath --sentinel-fuse NODE_SEA_FUSE_fce680ab2cc467b6e072b8b5df1996b2
if ($LASTEXITCODE -ne 0) { throw "postject injection failed" }

# --- Step 8: verify ---
if (-not (Test-Path $exePath)) { throw "convert.exe was not created" }
$size = (Get-Item $exePath).Length
Write-Output "  convert.exe: $([math]::Round($size/1KB)) KB"

# --- Step 9: write release plugin.json ---
@'
{
  "name": "docx-editor-wrapper",
  "version": "1.0.0",
  "appMinVersion": "3.9.10",
  "type": "convert",
  "entry": "convert.exe",
  "formats": ["docx"],
  "roles": ["viewer"],
  "args": [
    "${no_cache}",
    "--input",
    "${input_file}",
    "--output",
    "${output_file}"
  ],
  "description": "Preview .docx files as rendered HTML offline."
}
'@ | Set-Content (Join-Path $binDir "plugin.json") -Encoding UTF8
Write-Output "  plugin.json"

# --- Step 10: clean up build artifacts ---
Remove-Item $seaConfigPath -Force -ErrorAction SilentlyContinue
Remove-Item $blobPath -Force -ErrorAction SilentlyContinue

Write-Output ""
Write-Output "=== Build complete ==="
Write-Output "bin/ contents:"
Get-ChildItem -Recurse -Name $binDir | Sort-Object | ForEach-Object { "  $_" }
