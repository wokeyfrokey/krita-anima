# UI Handoff — Anima live shell → DeepSeek session

Date: 2026-12-21 (updated 2026-12-24). Prepared by the previous agent session.
This historical file is superseded for new UI work by
`UI_HANDOFF_NEXT_AGENT.md`; read AGENTS.md first — its token-sync + 3-step facade
contract + verification gates remain binding.

## 1. What is DONE and verified (do not redo)

| Fact | Evidence |
|---|---|
| Live shell mounts & renders inside desktop Krita | Commits `6d6a766b30`..`9ccaf762e7` on `fix/engine-build-blockers`; runtime stderr: 0 QML errors |
| `QByteArrayLiteral(var)` parse bug (fed 7 bytes) | Fixed: `QByteArray(kShellBindingQml)` in `libs/ui/AnimaShellOverlay.cpp` |
| `AnimaTokens` singleton in generated qmldir | `set_source_files_properties(... QT_QML_SINGLETON_TYPE TRUE)` in `qmlmodules/components/CMakeLists.txt` Qt6 block; deployed qmldir line 43: `singleton AnimaTokens 1.0 AnimaTokens.qml` |
| Phase 3D host: full-window overlay, scoped `QQuickStyle::setStyle("Basic")` (restores Fusion for Krita's own widgets) | `libs/ui/AnimaHostController.cpp`, commit `9ccaf762e7` |
| Shell pinned to design viewport 1180×820 centered (inline binding wrapper `Item{ AnimaCanvasShell{...} }`) | `AnimaShellOverlay.cpp` `kShellBindingQml`, commit `7702fee1ec` |
| Gates G1–G4 all exit 0 at HEAD | run `krita-anima-figma\scripts\check-all.cmd` to confirm |

Build loop: `C:\krita-qt6-build\rebuild-kritaui.cmd` (detached; log
`build-qa.log`; deploys `_install\bin\libkritaui.dll`). Launch for testing:
`_install\bin\krita.com` **from the `_install` tree only** (build tree
`fork qFatal`s), capture stderr; kill all `krita*` processes before copying DLLs.
Qt in use is **6.11.3** (`C:\krita-qt6-build\krita\_install\bin`), NOT `C:\Qt\6.8.0`.

## 2. The open problem (DeepSeek's job)

User report after all of the above: **"ISNT CLOSE to the Figma UI"** and
after the 1180×820 pin: **"no ui changes."** Interpretations to test, in order:

1. **The 1180×820 pin may not be observable**: on the user's window the shell
   may already have been ≤ design size, or the transparent letterbox reads as
   "same as before". First action: launch Krita, screenshot the window, and
   verify the shell item's actual geometry (`qDebug()` the shell's
   `width/height/x/y` from the root object after mount, or use
   `QT_QUICK_CONTROLS_STYLE=Basic` offscreen qml.exe probe of
   `krita-anima-figma/preview/MockLauncher.qml` as the reference render to diff
   against live).
2. **Figma reference availability**: `FIGMA_FILE_KEY` is set to the known file
   key; access-token values remain externalized as `${...}` placeholders and
   must never be inlined into committed files. Figma metadata, variable defs,
   design context, screenshots, and local Qt screenshot capture are all allowed.
   Scope each Figma visual call to one small component/sub-frame node ID; on a
   timeout, use metadata to descend one level and retry a smaller child.
3. **Content, not chrome**: facades are partly mock-backed (layers/brush
   thumbnails), `flipVertical()` is signal-only, brush size/flow external sync
   is unwireable — panels render structure but not populated Figma content.
   A "populated" Figma frame will never match an unpopulated runtime facade.
4. **Layout mode**: `AnimaCanvasShell.qml` is adaptive (`isCompact: width < 600`).
   Figma frames may depict variants the live shell at 1180 width doesn't enter.

## 3. Hard constraints for UI edits (from AGENTS.md, restated)

- Tokens: edit only `krita-anima-figma/tokens/kis-theme-tokens.json`, then
  `python krita-anima-figma/scripts/sync-figma-tokens.py`; verify `--check`.
  Never hand-edit `AnimaTokens.qml` / `qmldir` / never hardcode hex in QML.
- Every new control: identical property/method/signal names in the `*.qml`,
  `krita-anima-figma/preview/MockData.qml`, and `qmlmodules/components/Kis*Facade.{h,cpp}`
  (+ `FACADE_TO_CLASS` in `check-facade-contract.py`, + Qt6 block of
  `qmlmodules/components/CMakeLists.txt`).
- Qt6 gating: all Anima QML/facade registration stays inside
  `if (QT_MAJOR_VERSION STREQUAL "6")`; no `kritaui → kritaqmlcomponents` link
  edge (host bridge is meta-invocation only — keep it).
- Gates after any change: G1 `sync-figma-tokens.py --check`,
  G2 `check-ui-parity.py`, G3 `upstream-check.sh` (Git Bash explicitly),
  G4 `check-facade-contract.py`.
- Preview without compiling: `krita-anima-figma\preview\auto-preview.bat`.
- Do NOT commit in any `sunny-squid` worktree; do NOT commit `test.tif`,
  keystores, tokens.

## 4. Non-UI thread still live (coordinate, don't clobber)

Android CI (`.github/workflows/android-apk-qt6.yml`, same branch): 10
dispatched runs, ladder documented to run #10 (configure now reaches KF6
detection; failure = Qt6Widgets resolution from the KDE `ext_qt` android
packages). A tarball-content probe result lands at
`C:\Users\Wax\AppData\Local\Temp\opencode\depscan\qtprobe2.out` (checks which
`ext_qt` flavor carries `cmake/Qt6Widgets/` + host tools). Engram memories
#596/#597 hold the full failure ladder. UI work needs no Android changes;
avoid pushing both at once to the same branch.

## 5. Suggested first session steps for DeepSeek

1. `git log --oneline -8` + read this file + AGENTS.md.
2. Launch `_install\bin\krita.com` with a sample image, capture stderr,
   confirm shell geometry = 1180×820 centered (add a temporary `qWarning` in
   the binding if unsure — remove before commit).
3. Ask the user for the target Figma frame (screenshots pasted locally in
   chat) and diff region-by-region; classify each delta as token / geometry /
   content-facade / layout-mode before touching any file.
4. Iterate via preview mock first (auto-preview), live build second.

## 6. Figma source of truth (pre-pulled 2026-12-21)

- File: `Krita-Anima-—-UI-Draft`, **fileKey `xAiIHOCdzNChD6awdwaDH4`**
  (also set as user env var `FIGMA_FILE_KEY`, User scope).
- Pages/node ids: `0:1` 00_Tokens · `1:2` 01_Components ·
  **`1:3` 02_Tablet_1180x820** (root frame `1:277`
  `Tablet_1180x820_Workspace`, 1180×820) · `1:4` 03_Phone_390x844 ·
  `3:2` 04_Gallery_Welcome · `3:3` 05_Overlays_Menus · `3:4`
  06_Animation_Timeline · `3:5` 07_Brand_Motion · `15:2`
  08_Missing_Core_Fixes · `15:3` 09_Future_v2_Roadmap.
- **MCP rules (updated 2026-12-24):** Figma MCP server works with the existing
  session; call `figma.create_session({fileKey, description})` first and pass the
  returned `sessionId` on later calls. `get_metadata`, `get_variable_defs`,
  `get_design_context`, and `get_screenshot` are allowed, as are local Qt 6.8
  preview screenshots. Keep visual calls small: one component/sub-frame node ID
  at a time. On timeout, descend one level with metadata rather than retrying an
  oversized page. Note `get_variable_defs` may fail with "nothing selected" on a
  page ID; pass `1:277` (or `1:283` TopBar) for `02_Tablet` values. Re-pull
  metadata before editing a slice instead of relying on this summary.

### 6.1 `02_Tablet_1180x820` frame geometry contract (from get_metadata 1:3)

Workspace root `1:277` **1180×820**. All children use **absolute x/y inside
the 1180×820 root** (`Tablet` is not auto-layout). The live shell is mounted
at exactly 1180×820 centered (committed in `libs/ui/AnimaShellOverlay.cpp`,
`7702fee1ec`), so these numbers are directly comparable to live geometry.

| Node | id | x | y | w | h | notes |
|---|---|---|---|---|---|---|
| Artwork Canvas | 1:278 | 170 | 110 | 840 | 620 | sketch preview inside |
| **TopBar** | 1:283 | **16** | **14** | **1148** | **46** | floating bar; 16px side/bottom-inset from shell |
| └ Left Cluster | 1:284 | 11 | 5 | 196 | 36 | 5× `36×36` Btn (0,40,80,120,160); icon `20×20` inset `8,8` |
| └ Mode Switcher Pill | 1:315 | 469 | 6.5 | 210 | 33 | `PillTab` 3,3 `58×27`; 63,3 `66×27`; 131,3 `76×27` |
| └ Right Cluster | 1:322 | 941 | 5 | 196 | 36 | 4× `36×36` Btn (Brush/Smudge/Eraser/Layers) + Color Dot Slot at 160,0 (dot ellipse `28×28` at `4,4`) |
| **ThumbSidebar** | 1:344 | **16** | **180** | **50** | **486** | text `24`; SliderCapsule `9,33` `32×136`; Eyedropper `36×36` at `7,179`; SliderCapsule `9,225` `32×136`; text `85%`; Undo `36×36` at `7,393`; Redo `36×36` at `7,439` |
| BrushLibraryPopover | 1:366 | 1230 | 0 | 380 | 317 | off-frame spec sheet: header 350×18 @15,15; Tabs 288×27 @45; brush grid 350×216 @15,84 (2 cols `168×72`, 10px gap) |
| LayersDrawer | 1:406 | 1650 | 0 | 292 | 473 | header 262×18; Blend&Opacity 262×27 @15,45; 6× LayerRow `262×52` at y 84/148/212/276/340/404 (64 pitch) |
| ActionsPopover | 1:469 | 1230 | 380 | 300 | 313 | Tabs 279×27; 4 rows `270×44` y 84/140/196/252; ToggleSwitch `42×24` at x218 y10 |
| ColorStudioPopover | 1:500 | 1650 | 460 | 300 | 368 | Tabs 265×27; wheel wrap 270×172 @84 with 160×160 disc; Hex readout 270×31 @268; Detach palette 270×40 @311 |

### 6.2 Variable/effect diff — Figma frame `1:277` vs `kis-theme-tokens.json`

Pulled `get_variable_defs(1:277)`. Figma returns RGBA `#RRGGBBAA`; tokens use
QML ARGB `#AARRGGBB`. Deltas only — do not edit until approved.

| Figma variable | Figma value | token JSON | Status |
|---|---|---|---|
| `--text-primary` | `#ffffff` | `color.textPrimary = #F2F2F7` | **MISMATCH** (off-white vs white) |
| `--accent-primary` | `#0a84ff` | `color.accentBlue = #0A84FF` | ✓ |
| `--text-secondary` | `#ebebf5ad` | `color.textSecondary = #ADEBEBF5` | ✓ |
| `--surface-control` | `#ffffff14` | `color.controlFill = #14FFFFFF` | ✓ |
| `--surface-control-strong` | `#ffffff24` | `color.controlFillStrong = #24FFFFFF` | ✓ |
| `--surface-topbar` | `#1c1c1ed8` | `color.glassBg = #D81C1C1E` | ✓ |
| `--border-hairline` | `#ffffff1f` | `color.borderHairline = #1FFFFFFF` | ✓ |
| `--border-subtle` | `#ffffff12` | **no entry found** in token JSON | **MISSING** |
| Glass effect (TopBar & Sidebar) | `BACKGROUND_BLUR radius 24`; `DROP_SHADOW #00000052 offset (0,8) radius 24 spread 0` | `extended.blur.chromeBackdrop = 16` (reference-only); `color.glassShadow = #73000000` | **MISMATCH** – blur 16 vs 24; shadow 45% vs 32% black; offset (0,8)/radius 24 not tokenized in `GlassSurface` (uses MultiEffect `shadowVerticalOffset 5`, `shadowBlur 0.6`) |

### 6.3 Fast geometry hints (verified in source, 2026-12-21)

Hints to confirm against the live screenshot; classify as geometry/slice 1:

- `TopBar.qml`: implicitHeight = `minTouch + 12` where `minTouch =
  max(44, 48*uiScale)` → **60px at uiScale 1.0**, Figma is **46px**; glass
  bar height `max(46, minTouch+2)` = **50** vs 46; glass side margins
  `10+10` (bar x=10 w=1160) vs Figma inset **16** (bar x=16 w=1148);
  shell anchors `anchors.topMargin: 8` vs Figma **y=14**; `cornerRadius: 20`
  (check Figma radius from `01_Components`/`00_Tokens` before changing).
- `TopBar.qml` button clusters: shell top bar buttons must be `36×36` with
  `20×20` icons in the Figma frame, but `minTouch` for controls is `>=44`
  (G2 enforces hit targets >=44, so a `36×36` visual may need an invisible
  44dp touch area rather than shrinking the hit target; check G2 rules before
  editing — `check-ui-parity.py` flags explicit hit target < 44px).
- `TopBar.qml` `useSegmentedModes = modesEnabled && width >= 720` — live
  at 1180 it is segmented; ensure the 3 PillTab widths `58 / 66 / 76`,
  total pill `210×33`, and centered x=469 (center 574 = 1180/2 - 16) match.
- `ThumbSidebar.qml`: chrome panel `width = max(48, sidebarWidth*uiScale)`
  with `anchors.verticalCenter` + `left/right margins 8`; Figma places it
  **x=16, y=180, w=50, h=486** (not vertically centered: top 180, bottom
  666; shell height 820), and the SliderCapsules are `32×136`.

### 6.4 Scope & protocol for the UI session (from the user's kickoff, 2026-12-21)

- **Editable files:** `qmlmodules/components/qml/`,
  `krita-anima-figma/tokens/kis-theme-tokens.json`, and
  `krita-anima-figma/preview/MockData.qml`. **Do NOT touch** `libs/`,
  `plugins/`, or `packaging/` (host viewport pin already committed).
- Preserve every existing `property`/`signal`/`Kis*Facade`/`Kis*Model`
  binding; use AnimaGlass primitives (`GlassSurface`, `PillButton`,
  `CapsuleSlider`, `IosSwitch`, `PopoverCard`, `FloatingSurface`,
  `DrawerShell`, `AnimaIcon`); hit targets `>= 44dp`; no competitor app
  names anywhere.
- **First reply = Visual Gap List only (no edits)**, sliced:
  Slice 1 = `TopBar.qml` + `ThumbSidebar.qml`; Slice 2 = popovers/drawers
  (`BrushLibraryPopover.qml`, `LayersDrawer.qml`, `ActionsPopover.qml`,
  `ColorStudioPopover.qml`); Slice 3 = canvas chrome/overlays/adaptive
  (`AnimaCanvasShell.qml`, `PhoneBottomBar.qml`). Stop after Slice 1 plan
  for approval.
- One slice per turn; after each: all 4 gates exit 0, report
  `git diff --stat` + gate results.
- Relaunch loop if needed: kill `krita*`, run
  `C:\krita-qt6-build\rebuild-kritaui.cmd` (detached), then
  `C:\krita-qt6-build\krita\_install\bin\krita.com` with a sample image.
