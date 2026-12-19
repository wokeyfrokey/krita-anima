# `krita-anima` UI/UX Specification

> **Design Goal:** A canvas-first, touch-and-stylus-first drawing interface built with **Qt Quick / QML** (`org.krita.components` + `lager::`), using one adaptive codebase across Android tablets and phones.

---

## 1. Spatial Layout (Canvas-First Chrome)

The live canvas (`KisOpenGLCanvas2` / `KisOpenGLCanvasRenderer`) occupies **100% edge-to-edge**, keeping **85–95%** of the viewport unobstructed during active painting.

```text
+-------------------------------------------------------------------+
| [Gallery] [Actions] [Adjust] [Select/Xform]    [B] [S] [E] [L] (●)|  <- Floating Top Bar
|                                                                   |
| +-+                                                               |
| | |  <- Brush Size (vertical slider + live numeric badge)         |
| | |                                                               |
| |◉|  <- Quick Eyedropper button                                   |
| | |                                                               |
| | |  <- Opacity (vertical slider + live numeric badge)            |
| |↶|  <- Undo                                                      |
| |↷|  <- Redo                                                      |
| +-+                                                               |
|   (Flippable Edge Thumb Sidebar — Left or Right edge)             |
|                                                                   |
|                     FULL-BLEED CANVAS                             |
|                                                                   |
+-------------------------------------------------------------------+
```

### Floating Top Bar
- **Style:** Translucent frosted-dark surface, hairline border, rounded pill/bar geometry, respects Android system bar / cutout insets.
- **Left Cluster:**
  1. **Gallery** (returns to QML Welcome/Gallery screen; triggers background save via `DocumentSaverService`).
  2. **Actions / Settings** (Canvas, Share/Export, Prefs, Help, Interface Scale).
  3. **Adjustments / Filters** (non-destructive/filter quick popover).
  4. **Selection & Transform** (selection modes, transform tool).
- **Right Cluster:**
  1. **Brush (`B`)** — activates freehand brush; second tap opens Brush Library & Studio popover.
  2. **Smudge (`S`)** — activates smudge/blend preset; second tap opens Brush Library & Studio popover.
  3. **Eraser (`E`)** — toggles eraser mode / eraser preset; second tap opens Brush Library & Studio popover.
  4. **Layers (`L`)** — toggles auto-dismissing Layers Drawer.
  5. **Active Color Dot (`●`)** — displays current foreground color; tap opens Color Studio popover.

### Flippable Edge Thumb Sidebar
- Anchored to **left** or **right** edge (user-configurable for left/right-handed artists).
- Collapsible / hidden automatically in Canvas-Only Focus Mode (`FourFingerTap`).
- Top-to-bottom order:
  1. **Brush Size** vertical slider with live numeric badge shown while dragging (bound to `KisCanvasResourceProvider`).
  2. **Quick Eyedropper** button (tap or press-and-hold to invoke color sampler).
  3. **Opacity** vertical slider with live numeric badge shown while dragging.
  4. **Undo / Redo** buttons directly below Opacity.

---

## 2. Design Tokens (`KisTheme`)

Extend `qmlmodules/components/KisTheme.h` with explicit mobile/touch tokens instead of relying solely on desktop `KColorScheme`:

| Token Group | Token / Spec | Value / Rule |
| :--- | :--- | :--- |
| **Touch Targets** | `minTouchTarget` | `44dp` minimum (`48dp` recommended for primary actions and toolbar icons) |
| **Surfaces (Dark-Mode First)** | `surfaceCanvasChrome` | Translucent dark (`rgba(22, 22, 26, 0.78)` with subtle blur where GPU budget permits) |
| | `surfacePopover` | Elevated translucent dark (`rgba(28, 28, 34, 0.90)`) |
| | `surfaceCard` | `rgba(42, 42, 50, 0.95)` |
| | `borderHairline` | `rgba(255, 255, 255, 0.10)`, `1dp` |
| **Corner Radii** | `radiusBar` / `radiusPopover` / `radiusCard` | `16dp` / `18dp` / `12dp` (`999dp` for pills/color dot) |
| **Spacing Scale** | `spaceXS / SM / MD / LG / XL` | `4dp / 8dp / 12dp / 16dp / 24dp` |
| **Typography Scale** | `fontBadge / fontBody / fontSection / fontTitle` | `11sp / 13sp / 15sp / 20sp` (system sans; tabular numerals for numeric badges) |
| **Accent & State** | `accentActiveTool` | High-contrast tint on active tool icon/pill; clear pressed/disabled states |

*Scaling Note:* All tokens must scale using standard Qt 6 device-pixel-ratio metrics (replacing the patched `QPlatformScreen::densityAdjustment` in `libs/ui/KisAndroidScaling.cpp`).

---

## 3. Gesture & Input Contract

Grounded in `libs/ui/input/` and `krita/data/input/kritadefault.profile`:

| Gesture / Input | Action | Implementation Hook | Status |
| :--- | :--- | :--- | :--- |
| **2-Finger Tap** | Undo | `KisTouchGestureAction::UndoActionShortcut` (`TwoFingerTap` in `kritadefault.profile:79`) | Existing |
| **3-Finger Tap** | Redo | `KisTouchGestureAction::RedoActionShortcut` (`ThreeFingerTap` in `kritadefault.profile:80`) | Existing |
| **4-Finger Tap** | Toggle Canvas-Only / Fullscreen Focus Mode | `KisTouchGestureAction::ToggleCanvasOnlyShortcut` (`FourFingerTap` in `kritadefault.profile:81`) | Existing |
| **Pinch / Twist / 2-Finger Drag** | Fluid Zoom / Rotate / Pan | `kis_zoom_and_rotate_action.cpp`, `KisCanvasNavigationActionStrategyTouch.cpp`, `kis_shortcut_matcher.h` | Existing (needs Android slop tuning) |
| **1-Finger Hold (`OneFingerHold`)** | Instant Eyedropper loupe offset above finger | `KisTouchHoldEventsPostponer` (`libs/ui/input/KisTouchHoldEventsPostponer.h`) + `KisAsyncColorSamplerHelper` (`libs/ui/tool/KisAsyncColorSamplerHelper.h`) + `kis_color_sampler_stroke_strategy.*` | Partial (loupe overlay needed in Phase 4) |
| **Stylus vs. Touch Separation & Palm Rejection** | Ignore stray palm/finger strokes while stylus is active | `KisInputEventsEater` (`tabletIsInProximity`, `libs/ui/input/KisInputEventsEater.cpp`) + `MainActivity.java` | Existing (migrate Qt5 cursor reflection in Phase 1) |
| **Draw-and-Hold** | Snap freehand stroke to geometric line/arc/ellipse/polyline | Greenfield recognizer in `libs/ui/tool/kis_tool_freehand*` | Planned (Phase 5) |

**Input-Routing Rules for Floating Chrome:**
- Chrome items consume hits strictly within their visible opaque/translucent bounds (`44–48dp` minimum).
- Empty regions between top-bar clusters and sidebar edges pass all touch and stylus events straight through to `KisOpenGLCanvas2`.
- Active drawing strokes must never be interrupted by chrome hover/focus changes.

---

## 4. Transient Popovers & Drawers

All secondary workflows replace permanent desktop dockers with **transient overlays** that **auto-dismiss immediately on stylus canvas touch** (unless explicitly pinned in Tablet Mode):

1. **Brush Library & Studio Popover**
   - Two-pane or tabbed view: **Library** (category list + stroke-preview cards) and **Studio** (compact property sliders bound to existing `lager::` paintop models in `plugins/paintops/libpaintop`).
   - Built with `org.krita.components` controls (`DoubleSliderSpinBox.qml`, `CurveWidget.qml`, `AngleSelector.qml`, `ResourceView.qml`).
2. **Layers Drawer**
   - Backed by `KisNodeModel` (`libs/ui/kis_node_model.h`).
   - Row contents: live async thumbnail, layer name, visibility toggle, inline lock/alpha-lock state.
   - Interactions: tap to select, drag-to-reorder, swipe actions (Duplicate, Lock/Alpha-Lock, Delete), inline blend mode picker & opacity slider.
3. **Color Studio Popover**
   - Tabs: Disc, Square, Harmony, Values, Palettes.
   - Must preserve ICC / display color management via `kis_display_color_converter`.
   - Includes a **detachable mini-palette** mode (small draggable pill overlay that can remain visible while painting).
4. **Radial Quick Menu**
   - QML replacement for `KisPopupPalette` (`libs/ui/kis_popup_palette.h`, 1,603 lines in `.cpp`).
   - Configurable radial action slots (e.g., Flip Horizontal, Copy/Paste, Alpha Lock, Clear Layer, Tool shortcuts) decoupled from `KisFavoriteResourceManager` and `KoColorDisplayRendererInterface`.
5. **Gallery / Welcome Screen**
   - Full-screen QML replacement for `KisWelcomePageWidget` (`libs/ui/KisWelcomePageWidget.h`).
   - Features: responsive artwork grid, stack/folder grouping metadata, search/sort, and a streamlined **New Canvas** sheet (preset dimensions, DPI, color profile/bit depth).

---

## 5. Responsive Breakpoints

One QML codebase adapts cleanly across form factors once `AndroidManifest.xml` `<supports-screens>` enables `normalScreens` and `smallScreens` (Phase 5):

| Breakpoint | Width Class | Chrome Layout | Popover / Drawer Behavior |
| :--- | :--- | :--- | :--- |
| **Tablet Mode (Expanded)** | `>= 600dp` (landscape/portrait tablets, foldables unfolded) | Floating top bar (left + right clusters) + flippable vertical edge thumb sidebar | Anchored popovers under triggering button; optional pin/detach for Color mini-palette |
| **Phone Mode (Compact)** | `< 600dp` (phones, narrow split-screen) | Minimal top bar (Gallery, Undo, Redo, Overflow) + **compact bottom thumb toolbar** (Brush, Smudge, Eraser, Layers, Color) + compact collapsible size/opacity scrubbers | Full-width **swipe-down bottom sheets** (dismiss via drag handle down or canvas tap) |

### Popup Implementation Note
During Phase 2 (`KisQQuickWidget` host), popovers must handle the existing `qmlmodules/components/qml/+qquickwidget/PopupBase.qml` workaround. After moving to a full Qt Quick scene/underlay (if triggered by the Phase 2 Go/No-Go gate), migrate all popovers to native Qt Quick `Popup`/`Drawer` items with uniform backdrop dim and auto-dismiss behavior.
