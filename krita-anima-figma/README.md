# `krita-anima` Figma MCP Integration

Design-to-code handoff workspace connecting Figma design files to `krita-anima`'s **Qt 6 / QML** UI (`org.krita.components` and `KisTheme`).

> **Rule of Thumb for MCP Exports:** Design assets and frames in Figma map **exclusively to QML (`org.krita.components`)** and C++/`lager::` ViewModels — **never** to legacy Qt Designer `.ui` files or desktop `QtWidgets`.

---

## 1. Environment Variables & Connecting Figma MCP

Do **not** commit real credentials. Configure these environment variables locally in your shell or MCP client:

```bash
export FIGMA_ACCESS_TOKEN="<your-personal-access-token>"
export FIGMA_FILE_KEY="<your-figma-file-key>"
```

Use [`figma-mcp-config.json`](figma-mcp-config.json) as a template for your local MCP client configuration (copy it to an untracked local override such as `figma-mcp-config.local.json` or `.env`). Never commit `.env` or any file containing a `figd_` token.

---

## 2. Recommended Figma Page Naming Convention

Keep Figma pages organized with predictable prefixes so MCP queries stay fast and deterministic:

| Page Name | Contents |
| :--- | :--- |
| **`00_Tokens`** | Color tokens, typography scale, spacing scale, corner radii, elevation/backdrop blur |
| **`01_Primitives`** | `44–48dp` icon buttons, vertical sliders with live numeric badges, pills, toggles, badges |
| **`02_MVP_Slice`** | Gallery / Welcome Screen, Floating Edge Thumb Sidebar, Layers Drawer (Phase 2) |
| **`03_Popovers_Studios`** | Brush Library & Studio, Color Studio (+ detachable mini-palette), Radial Quick Menu, Eyedropper Loupe (Phase 4) |
| **`04_Adaptive_Phone`** | Compact bottom toolbar, swipe-down bottom sheets, narrow split-screen variants (Phase 5) |
| **`05_Power_Features`** | Filter Layer bottom slider bar, Vector/Text contextual top bar, Animation filmstrip, Transform pill bar, Assistants overlay |

---

## 3. Sync Workflow

1. Fetch target frame metadata and design variables from Figma MCP.
2. Validate against [`tokens/kis-theme-tokens.json`](tokens/kis-theme-tokens.json).
3. Look up target QML files and C++/`lager::` bindings in [`mappings/component-map.md`](mappings/component-map.md).
4. Follow every verification step in [`scripts/sync-checklist.md`](scripts/sync-checklist.md) before opening a PR or committing.

See [`../specs-krita-anima/UI_SPEC.md`](../specs-krita-anima/UI_SPEC.md) and [`../specs-krita-anima/MILESTONES.md`](../specs-krita-anima/MILESTONES.md) for the authoritative UI spec and milestone roadmap.
