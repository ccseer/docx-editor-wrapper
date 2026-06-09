# docx-editor-wrapper

**A DOCX preview plugin for Seer** — press Space on any `.docx` file and instantly preview it as rendered HTML, powered by [docx-editor](https://github.com/eigenpal/docx-editor).

## Features

- **Instant DOCX preview** in Seer — press Space on any `.docx` file
- **Faithful rendering** via docx-editor: paragraphs, tables, images, fonts, headings, lists
- **Comments and tracked changes** visible in the preview
- **Offline** — no network access required
- **Read-only** preview, no editing controls
- **Release package** has zero runtime dependencies — no Node.js needed after install

## Building

Requirements: Node.js 18+, npm.

```powershell
.\docx_plugin_mvp\runtime\setup.ps1
.\build-release.ps1
```

This produces `bin/convert.exe` — a standalone 88 MB SEA executable (includes Node.js runtime).

## Use with Seer

**[Seer](https://1218.io)** is the quick-look file preview tool for Windows. Press Space on any file to preview it instantly.

1. Download **[Seer](https://1218.io)**
2. Run `.\docx_plugin_mvp\runtime\setup.ps1` to install dependencies
3. Copy the `docx_plugin_mvp` folder to a stable location on your machine
4. In Seer, go to **Settings → Plugins → Install** and select the folder
5. Press Space on any `.docx` file to preview

### Release package

The `bin/` directory is a self-contained release artifact that can be installed directly:

```
bin/
├── plugin.json          ← Seer metadata
├── convert.exe          ← Standalone executable (88 MB)
└── runtime/
    ├── docx-preview.js  ← Client-side DOCX renderer
    └── jszip.min.js     ← ZIP support
```

No Node.js or setup needed when using `bin/`.

## License

Apache 2.0 — see [LICENSE](LICENSE) and [NOTICE](NOTICE).
