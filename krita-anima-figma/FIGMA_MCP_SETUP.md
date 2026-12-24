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
(five flat canonical groups: `color`, `layout`, `radius`, `motion`, `opacity`,
plus a reference-only `extended` block). Create the Figma variables with
**identical names** so MCP pulls map mechanically. The JSON is the single
source of truth — `qmlmodules/components/qml/AnimaTokens.qml` (a
`pragma Singleton`) is **generated** from it by
[`scripts/sync-figma-tokens.py`](scripts/sync-figma-tokens.py) and must never
be hand-edited. All components bind to `AnimaTokens.<key>` instead of local
mirrors:

| Token path | Value | Generated QML property | Primary consumers |
|---|---|---|---|
| `color.glassBg` | `#D81C1C1E` | `AnimaTokens.glassBg` | TopBar, ThumbSidebar chrome |
| `color.popoverBg` | `#F0242426` | `AnimaTokens.popoverBg` | PopoverCard, live badges |
| `color.accentBlue` | `#0A84FF` | `AnimaTokens.accentBlue` | active tools, fills, handles |
| `color.borderHairline` | `#1FFFFFFF` | `AnimaTokens.borderHairline` | glass rims |
| `color.textPrimary` / `textSecondary` | `#F2F2F7` / `#ADEBEBF5` | same keys | labels, icon tints |
| `layout.topBarHeight` / `sidebarWidth` / `touchTargetMin` | 46 / 50 / 44 | verbatim | chrome metrics |
| `radius.glass` / `popover` / `card` / `button` / `pill` | 16 / 16 / 12 / 10 / 999 | `radiusGlass` … | corners |
| `motion.popoverEnterMs` / `popoverExitMs` | 180 / 140 | `motionPopoverEnterMs` … | all popover/drawer enter-exit transitions |
| `motion.switchMs` / `buttonMs` / `badgeFadeMs` | 160 / 110 / 140 | `motionSwitchMs` … | tints, fades |
| `motion.pressScale` | 0.95 | `motionPressScale` | PillButton & chrome press |
| `motion.springStiffness` / `springDamping` | 3.2 / 0.32 | `motionSpringStiffness` / `motionSpringDamping` | SpringAnimation behaviors |
| `opacity.glass` / `popover` / `disabled` | 0.85 / 0.94 / 0.4 | `opacityGlass` … | surfaces |

After any token edit re-run `python krita-anima-figma/scripts/sync-figma-tokens.py`
(the `--check` flag fails on drift and is used by CI).

> Migration note: the old nested W3C layout (`color.surface.canvasChrome`,
> `size.touchTarget.min`, …) and per-component `readonly property color`
> mirrors are retired; components now bind directly to `AnimaTokens.*`.

## 3. SVG icon export rules (custom tool icons)

Checklist: [`mappings/icon-manifest.md`](mappings/icon-manifest.md).

* **Frame / viewBox:** `24 x 24`, `2 px` inner safe padding → 20x20 optical art.
* **Style:** monoline strokes `1.75–2 px`, round caps & joins,
  **outline strokes before export** (zero render drift Android ↔ Windows).
* **Color:** flat `#FFFFFF` only — QML tints dynamically via `MultiEffect`
  colorization (`AnimaTokens.textPrimary` resting / `AnimaTokens.accentBlue`
  active / `AnimaTokens.textSecondary` disabled).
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

## 5. Optional future slot: Lottie vector animations (strictly optional)

All current motion is built on **Qt 6 Quick's native animation engine only**
(`SpringAnimation`, `Behavior`, `NumberAnimation`, `ColorAnimation`) — zero
external dependencies, zero extra DLLs/SOs for `windeployqt` or
`anima-build-apk.sh`, and everything animates on the GPU through transforms,
opacity, and color tints.

If richer vector animation is ever wanted (animated `SetupWizard.qml`
illustrations, an empty-Gallery state, a morphing mode-switch glyph), the
planned slot is **Lottie** via the official `qt/qtlottie` QML module:

1. Export the animation as **Lottie JSON** from Figma (LottieFiles plugin) or
   After Effects (Bodymovin).
2. Drop the `.json` files into `qmlmodules/components/qml/animations/`.
3. Play them with `import QtQuick.Lottie` → `Lottie { source: "animations/…json" }`.

The slot stays **guarded and optional on purpose**: no component imports
`QtQuick.Lottie` today, and `qml6`/`auto-preview.bat` must keep working on any
machine whose `C:\Qt` install lacks the `Qt6::Lottie` module. If it is adopted,
wrap playback behind a `Loader` + module availability check so preview builds
never break, and do **not** reach for heavier third-party engines (Rive, Spine,
custom GL particle libs) — they add Windows + Android-NDK C++ dependencies and
fight Krita's color-managed `KisOpenGLCanvas2` context for no benefit in UI
chrome.

## 6. Brand & Motion audit — page `07_Brand_Motion` (frame 4:329)

Batch 12 was signed off using structured metadata only. The current project
contract permits multimodal Figma tools (`get_design_context`, `get_screenshot`)
and local Qt preview screenshots for UI parity and redesign; keep each call
scoped to one small component/sub-frame node.

### 6.1 Brand asset drop zones (placeholders only — no artwork committed)

| Figma node | Slot | Canvas size | QML landing point |
|---|---|---|---|
| `4:334` | `AppIcon_DropZone` — "APP ICON SLOT" | 200 × 200 px | app icon / packaging assets (out of QML scope) |
| `4:337` | `Wordmark_DropZone` — "TOPBAR / GALLERY WORDMARK" | 360 × 200 px | `TopBar.qml` / `GalleryScreen.qml` header (replace text label with `Image` when exported) |
| `4:340` | `SplashLogo_DropZone` — "SPLASH SCREEN MARK" | 440 × 200 px | splash / welcome screen (`GalleryScreen` welcome mode) |

Export drops as PNG (transparent) or SVG via the §3 icon rules. There are **no
Lottie files and no `animations/` directory in the repo today** — §5's slot
remains purely prospective and `qml6` preview runs without `Qt6::Lottie`.

### 6.2 Motion spec cells vs. canonical `motion` tokens

| Figma cell | Spec | Status in QML |
|---|---|---|
| `4:346` Popover Open / Close | 180 ms OutCubic, scale 0.94 → 1.0 + fade | ✅ canonical: `motionPopoverEnterMs = 180` / `motionPopoverExitMs = 140`, enter scale 0.94; every popover/drawer enter-exit transition binds these tokens |
| `4:350` Layers Drawer Slide | 220 ms Spring (damping 0.85), TranslateX 24 → 0 + fade | ⚠ deviation: drawer uses the fade + 0.94-scale popover family (its `x` is a positional binding; a translate spring would fight it). Kept — visual intent (soft material pop-in) preserved |
| `4:355` Phone Bottom Sheet | 260 ms interactive drag to detent | ⚠ partial: sheets fade via `motionPopoverEnterMs`; swipe-down dismiss exists on `LayersDrawer` compact mode, free-drag detent physics not implemented |
| `4:358` 4-Finger Focus Fade | 160 ms EaseInOut, chrome opacity 1 → 0 | ❌ not implemented: no 4-finger gesture handler / immersive chrome mode exists yet |
| `4:362` Eyedropper Loupe | 120 ms OutBack, scale 0.6 → 1.0 above finger | ✅ implemented Batch 12: `EyedropperLoupe` ring scales 0.6 → 1.0 with a 120 ms OutBack behavior alongside the existing fade |
| `4:366` Mode Switcher Pill | 200 ms OutExpo sliding accent capsule | ⚠ deviation: segmented `PillButton` tabs cross-fade their fills via `motionButtonMs` + `ColorAnimation` instead of one sliding indicator (same visual language, no shared capsule) |

Remaining literal durations in components (shell `anchors.bottomMargin`/`y`
slides, `SetupWizard` fades, bar fades, `StatusToast`, quick-action swipe)
describe chrome motions **not covered by any 07-page cell** and intentionally
stay literal until the spec assigns them timings.

### 6.3 LayerRow meta (deferred from Batch 3 — resolved)

Every Figma `LayerRow` instance (`I1:415;1:262` family) carries a
`"Normal · 100%"` sub-label bound `--text-secondary`. `LayersDrawer.qml` now
renders `blendMode · opacity%` under the layer name from the model's
`blendMode` / `opacity` roles (`KisLayersDrawerModel::roleNames`), hidden when
the model exposes no blend mode.
