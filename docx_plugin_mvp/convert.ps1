$ErrorActionPreference = "Stop"

function Get-ArgValue {
    param(
        [string[]]$ArgsList,
        [string]$Name
    )

    for ($i = 0; $i -lt $ArgsList.Length; $i++) {
        if ($ArgsList[$i] -eq $Name) {
            if ($i + 1 -ge $ArgsList.Length) {
                throw "Missing value for $Name"
            }
            return $ArgsList[$i + 1]
        }
    }

    throw "Argument not found: $Name"
}

function Find-NodePath {
    $pathsToCheck = @()

    # 1. Check PATH first
    $fromPath = (Get-Command "node" -ErrorAction SilentlyContinue).Source
    if ($fromPath) { return $fromPath }

    # 2. Common install locations
    $pathsToCheck += @(
        "$env:ProgramFiles\nodejs\node.exe",
        "${env:ProgramFiles(x86)}\nodejs\node.exe",
        "$env:LOCALAPPDATA\fnm\nodejs\*\node.exe",
        "$env:ProgramFiles\Microsoft Visual Studio\*\Professional\MSBuild\Microsoft\VisualStudio\NodeJs\node.exe",
        "$env:ProgramFiles\Microsoft Visual Studio\*\Enterprise\MSBuild\Microsoft\VisualStudio\NodeJs\node.exe",
        "$env:ProgramFiles\Microsoft Visual Studio\*\Community\MSBuild\Microsoft\VisualStudio\NodeJs\node.exe",
        "$env:USERPROFILE\AppData\Roaming\nvm\*\node.exe"
    )

    foreach ($pattern in $pathsToCheck) {
        $results = Resolve-Path $pattern -ErrorAction SilentlyContinue
        if ($results) {
            return $results[-1].Path
        }
    }

    return $null
}

$inputPath = Get-ArgValue -ArgsList $args -Name "--input"
$outputStem = Get-ArgValue -ArgsList $args -Name "--output"

if (-not (Test-Path -LiteralPath $inputPath)) {
    Write-Error "Input file not found: $inputPath"
    exit 2
}

$outputDir = Split-Path -Parent $outputStem
if ($outputDir -and -not (Test-Path -LiteralPath $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir | Out-Null
}

$outputHtml = "$outputStem.html"
$runtimeDir = Join-Path $PSScriptRoot "runtime"
$viewerDir = Join-Path $runtimeDir "docx-viewer"
$convertScript = Join-Path $viewerDir "convert.js"

if (-not (Test-Path -LiteralPath $convertScript)) {
    Write-Error "Runtime converter not found: $convertScript"
    exit 4
}

$nodePath = Find-NodePath
if (-not $nodePath) {
    Write-Error "Node.js is required. Install from https://nodejs.org/ or activate your Node version manager (nvm/fnm)."
    exit 6
}

& $nodePath $convertScript --input $inputPath --output $outputStem
$code = $LASTEXITCODE
if ($code -ne 0) {
    exit $code
}

if (-not (Test-Path -LiteralPath $outputHtml)) {
    Write-Error "Expected html output not found: $outputHtml"
    exit 5
}

exit 0
