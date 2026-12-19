# Figma MCP Integration Contract

How custom designs flow into `krita-anima`'s Qt 6 QML shell. This repo stores
**templates only** — never credentials.

## 1. Local environment variables

Set these on your machine; nothing secret is ever committed:

```powershell
# Windows (PowerShell, persists for your user)
[Environment]::SetEnvironmentVariable("FIGMA_ACCESS_TOKEN", "figd_your_personal_access_token", "User")
[Environment]::SetEnvironmentVariable("FIGMA_FILE_KEY",     "your_figma_file_key",             "User")
```

```bash
# Git Bash / CI
export FIGMA_ACCESS_TOKEN="figd_your_personal_access_token"
export FIGMA_FILE_KEY="your_figma_file_key"
```

`figma-mcp-config.json` references them via `${FIGMA_ACCESS_TOKEN}` /
`${FIGMA_FILE_KEY}` placeholders only. For a client-specific override copy the
template to `figma-mcp-config.local.json` (git-ignored, never committed).
`upstream-check.sh` fails the build boundary if any real `figd_` token appears
in the tracked config.

## 2. Token → QML mapping (1:1 contract)

Design tokens live in [`tokens/kis-theme-tokens.json`](tokens/kis-theme-tokens.json)
(W3C Design Tokens format). Create the Figma variables with **identical names**
so MCP pulls map mechanically. Each QML component declares its mirrors as
`readonly property color` under the same semantic key:

| Token path | Value | QML property (per component) |
|---|---|---|
| `color.surface.canvasChrome` | `#D81C1C1E` | `colorSurfaceChrome` (TopBar, ThumbSidebar) |
| `color.surface.popover` | `#F0242426` | `colorSurfacePopover` (all popovers/drawers) |
| `color.surface.card` | `#323234` | `colorCard` |
| `color.surface.cardHover` | `#3E3E42` | `colorCardHover` |
| `color.border.hairline` | `#22FFFFFF` | `colorHairline` |
| `color.accent.activeTool` | `#0A84FF` | `colorAccent` |
| `color.text.primary` | `#F2F2F7` | `colorTextPrimary` |
| `color.text.secondary` | `#98989D` | `colorTextSecondary` |
| `size.touchTarget.min/recommended` | 44 / 48 dp | `minTouch` |
| `radius.*` | 8 / 12 / 18 / pill | Rectangle `radius` literals |
| `size.icon.*` | 24 grid | `AnimaIcon.size` default |

> Migration note: components still carrying legacy mirrors (`#4DA3FF` accent,
> `#F4F4F8` text) converge to this canonical table in the dark-glass restyle
> pass; new code binds to the values above.

## 3. SVG icon export rules (custom tool icons)

Checklist: [`mappings/icon-manifest.md`](mappings/icon-manifest.md).

* **Frame / viewBox:** `24 x 24`, `2 px` inner safe padding → 20x20 optical art.
* **Style:** monoline strokes `1.75–2 px`, round caps & joins,
  **outline strokes before export** (zero render drift Android ↔ Windows).
* **Color:** flat `#FFFFFF` only — QML tints dynamically via `MultiEffect`
  colorization (`#F2F2F7` resting / `#0A84FF` active / `#98989D` disabled).
  Multi-color artwork is flattened to the single active tint, so keep hue
  decisions in code, not in the SVG.
* **Filename:** exactly the manifest name (`brush.svg`, `alpha-lock.svg`, …),
  kebab-case.
* **Drop-in target:** `qmlmodules/components/qml/icons/`.
  `AnimaIcon.qml` discovers new files automatically in the zero-compile
  preview — until then each slot renders its fallback glyph, never a broken
  image box.

## 4. Verify loop

```powershell
# Qt auto-installs on first run, then launches the live mock UI:
krita-anima-figma\preview\auto-preview.bat
# drop an SVG into qmlmodules/components/qml/icons/ → relaunch → icon appears
```
