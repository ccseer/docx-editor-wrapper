# Install

## Prerequisites

- **Node.js** (v18+) must be installed.
  - Download from https://nodejs.org/
  - Or use a version manager: `nvm`, `fnm`, `volta`
  - Verify: `node --version` in a terminal

- **Seer** with convert plugin support (default install).

## One-Time Setup

Run this from the plugin directory to install the converter dependencies:

```powershell
.\runtime\setup.ps1
```

This runs `npm install` inside `runtime/docx-viewer/`. The `node_modules/`
folder is created there.

## Seer Install

1. Copy the entire `docx_plugin_mvp` folder somewhere stable (e.g.
   `C:\Users\<you>\seer-plugins\docx_plugin_mvp\`).

2. **Verify the folder contains**:
   ```
   plugin.json
   convert.ps1
   runtime/
     docx-viewer/
       convert.js
       node_modules/          ← must exist after setup
       package.json
   _sample.docx               ← for immediate testing
   ```

   > End users who only want the prebuilt plugin can skip setup and copy the
   > `bin/` folder instead — it is self-contained (no Node.js required).

3. Open Seer → Settings → Plugins → Install.

4. Browse to the plugin folder and select it.

5. After install, confirm the plugin is listed as:
   - **Type:** convert
   - **Format:** docx
   - **Status:** enabled

6. Test with the bundled sample:
   - Open `_sample.docx` from the plugin folder in Seer.
   - You should see the document content rendered as HTML.

7. If the preview shows an error or blank page:
   - Run the verification script (see below).
   - Check that Node.js is on PATH or in a standard install location.

## Verification

From the plugin directory, run:

```powershell
.\test_real_output.ps1
```

Expected output:
```
Created sample docx: ...
Converted: ... → ...\out\*.html (N image(s) inlined)
PASS: real docx converted to HTML
```

## Troubleshooting

| Symptom | Likely cause | Fix |
|---------|-------------|-----|
| `Node.js is required` | Node not found by the launcher | Install Node.js from https://nodejs.org/ |
| `Runtime converter not found` | `setup.ps1` was not run | Run `.\runtime\setup.ps1` |
| `Input file not found` | Seer path issue | Ensure the `.docx` exists and is readable |
| Blank preview after success | Seer web viewer issue | Open the generated `.html` in a browser to confirm it works |

## Uninstall

Remove the plugin folder from Seer's plugin settings, then delete the directory.
