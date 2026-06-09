# Runtime Contract

## Current Runtime (Phase 1 — Faithful Viewer)

The `docx-viewer/` directory contains a Node.js-based converter that packages
the source `.docx` into a generated HTML preview and renders it with
`docx-preview`.

**Entry point:** `convert.js <input.docx> <output.html>`

Input: source `.docx` path
Output: final `.html` path
Exit 0: success, HTML file written
Non-zero: failure, no valid HTML produced

**Dependencies:** Node.js runtime and installed viewer dependencies, provisioned
via `setup.ps1`.

**Output:** A single generated HTML preview file that:
- Embeds the source `.docx` payload as base64
- References stable runtime JS from the plugin directory
- Preserves `docx-preview` fidelity at view time
- Does not require the original `.docx` to remain accessible after conversion
- Remains read-only in Seer

## Launcher Chain

```
Seer → convert.ps1 → node convert.js <input.docx> <output.html>
```

- `convert.ps1` — Seer detects `.ps1` and invokes via `powershell -File`; script
  parses `--input`/`--output`, finds Node.js, invokes the converter
- `convert.js` — reads `.docx`, embeds it into HTML, and wires the generated
  page to the plugin's `docx-preview` runtime

## Stub Runtime (Deprecated)

`stub-convert.ps1` is preserved for reference only.

## Future Runtime (Fully Static Export Phase)

The launcher chain and `plugin.json` will not change when upgrading. Replace
`convert.js` with a static HTML exporter while keeping the same CLI contract.
