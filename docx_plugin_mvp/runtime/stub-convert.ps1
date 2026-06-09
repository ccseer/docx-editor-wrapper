param(
    [Parameter(Mandatory = $true)]
    [string]$InputPath,

    [Parameter(Mandatory = $true)]
    [string]$OutputHtml
)

$name = [System.IO.Path]::GetFileName($InputPath)
$escapedName = [System.Net.WebUtility]::HtmlEncode($name)

$html = @"
<!doctype html>
<html>
<head>
  <meta charset="utf-8" />
  <title>$escapedName</title>
  <style>
    body { font-family: "Segoe UI", sans-serif; margin: 24px; }
    .box { border: 1px solid #ccc; padding: 16px; border-radius: 8px; }
    .label { color: #666; font-size: 12px; text-transform: uppercase; }
    .name { font-size: 18px; margin-top: 8px; }
  </style>
</head>
<body>
  <div class="box">
    <div class="label">DOCX plugin stub output</div>
    <div class="name">$escapedName</div>
  </div>
</body>
</html>
"@

Set-Content -LiteralPath $OutputHtml -Value $html -Encoding UTF8
