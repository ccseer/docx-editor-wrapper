const fs = require("fs");
const path = require("path");
const { pathToFileURL } = require("url");

function escapeHtml(s) {
  return s.replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;").replace(/"/g,"&quot;");
}

function resolveAsset(name) {
  var p = path.resolve(__dirname, "runtime", name);
  if (fs.existsSync(p)) return p;
  p = path.resolve(__dirname, "node_modules", "docx-preview", "dist", name);
  if (fs.existsSync(p)) return p;
  p = path.resolve(__dirname, "node_modules", "jszip", "dist", name);
  if (fs.existsSync(p)) return p;
  throw new Error("Asset not found: " + name);
}

// Parse --input <path> --output <path> from argv
var inputPath = null, outputStem = null;
for (var i = 2; i < process.argv.length; i++) {
  if (process.argv[i] === "--input" && i + 1 < process.argv.length) {
    inputPath = process.argv[++i];
  } else if (process.argv[i] === "--output" && i + 1 < process.argv.length) {
    outputStem = process.argv[++i];
  }
}

if (!inputPath || !outputStem) {
  console.error("Usage: convert --input <file.docx> --output <stem>");
  process.exit(1);
}

inputPath = path.resolve(inputPath);
outputStem = path.resolve(outputStem);

if (!fs.existsSync(inputPath)) {
  console.error("Input not found: " + inputPath);
  process.exit(2);
}

var outputHtml = outputStem + ".html";
try {
  var title = path.basename(inputPath, ".docx");
  var docxBase64 = fs.readFileSync(inputPath).toString("base64");
  var runtimeJsPath = resolveAsset("docx-preview.js");
  var jsZipPath = resolveAsset("jszip.min.js");
  var runtimeJsUrl = pathToFileURL(runtimeJsPath).href;
  var jsZipUrl = pathToFileURL(jsZipPath).href;

  var html = '<!doctype html>\n<html lang="en">\n<head>\n  <meta charset="utf-8">\n  <meta name="viewport" content="width=device-width, initial-scale=1">\n  <title>' + escapeHtml(title) + '</title>\n  <style>\n    :root { color-scheme: light; --bg: #d9d9d9; --page-shadow: 0 2px 14px rgba(0,0,0,0.14); --text: #222; --muted: #666; --error: #a61b1b; }\n    * { box-sizing: border-box; }\n    html, body { width: 100%; min-height: 100%; margin: 0; background: var(--bg); color: var(--text); font-family: "Segoe UI", Arial, sans-serif; }\n    .app { min-height: 100vh; padding: 24px; }\n    .status { width: min(960px, calc(100vw - 48px)); margin: 0 auto 16px auto; padding: 10px 14px; border-radius: 10px; background: rgba(255,255,255,0.92); box-shadow: var(--page-shadow); font-size: 13px; color: var(--muted); }\n    .status.error { color: var(--error); }\n    #viewer { width: min(960px, calc(100vw - 48px)); margin: 0 auto; }\n    #viewer .docx-wrapper { background: transparent; padding: 0; }\n    #viewer .docx { color: var(--text); box-shadow: var(--page-shadow); margin-bottom: 24px; }\n  </style>\n</head>\n<body>\n  <div class="app">\n    <div id="status" class="status">Loading local DOCX preview...</div>\n    <div id="viewer"></div>\n  </div>\n  <script src="' + jsZipUrl + '"></script>\n  <script src="' + runtimeJsUrl + '"></script>\n  <script>\n    (async function () {\n      const sourceDocxBase64 = ' + JSON.stringify(docxBase64) + ';\n      var st = document.getElementById("status");\n      var vw = document.getElementById("viewer");\n      function s(m,e) { st.textContent = m; st.className = e ? "status error" : "status"; }\n      try {\n        if (!window.docx || typeof window.docx.renderAsync !== "function") throw new Error("docx-preview unavailable");\n        if (!sourceDocxBase64) throw new Error("DOCX payload empty");\n        var bin = atob(sourceDocxBase64), b = new Uint8Array(bin.length);\n        for (var i = 0; i < bin.length; i++) b[i] = bin.charCodeAt(i);\n        var blob = new Blob([b], {type:"application/vnd.openxmlformats-officedocument.wordprocessingml.document"});\n        await window.docx.renderAsync(blob, vw, null, {\n          className:"docx", inWrapper:true, ignoreWidth:false, ignoreHeight:false, ignoreFonts:false,\n          breakPages:true, renderHeaders:true, renderFooters:true, renderFootnotes:true, renderEndnotes:true,\n          renderComments:true, renderChanges:true, useBase64URL:true, experimental:true\n        });\n        st.style.display = "none";\n      } catch(e) { console.error(e); s(e&&e.message?e.message:String(e), true); }\n    })();\n  </script>\n</body>\n</html>';

  var outDir = path.dirname(outputHtml);
  if (outDir) fs.mkdirSync(outDir, { recursive: true });
  fs.writeFileSync(outputHtml, html, "utf-8");
  console.log("Generated: " + inputPath + " -> " + outputHtml);
} catch (err) {
  console.error("Failed: " + (err.message || err));
  process.exit(3);
}
