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

---

## 6. Direct-Manipulation & Krita-Exclusive Powerhouse Features

### Additional Direct-Manipulation Interactions (Target Parity)
- **Color Drop Fill:** Dragging the active color dot from the floating top bar directly onto an enclosed canvas area fills it; dragging left/right while holding adjusts the fill threshold live.
- **Direct Layer Gestures:** Swipe-left on a layer row for quick actions (Lock, Duplicate, Delete); two-finger swipe-right on a layer row to toggle Alpha Lock; drag-and-drop to reorder or clip.
- **Quick-Pinch Snap-to-Fit:** Fast two-finger inward pinch snaps the canvas cleanly to fit the viewport.

### Krita-Exclusive Features — Touch-First Mobile Design

These capabilities differentiate `krita-anima` from streamlined mobile illustration apps while staying strictly touch-first and free of shrunk desktop dialogs:

| Krita-Exclusive Feature | Why Streamlined Mobile Apps Lack It | Touch-First Mobile Design for `krita-anima` |
| :--- | :--- | :--- |
| **1. Non-Destructive Filter Layers & Filter Masks** | Most mobile apps only apply destructive adjustments (baking blur/curves directly into pixels). | Inside the **Layers Drawer**, add a `+` quick-sheet option for **Filter Layer / Mask**. Tapping it opens the filter's compact QML slider bar docked at the bottom edge so users tweak live values over the canvas and toggle/reorder it like any normal layer. |
| **2. True Vector Layers & Text Editing** | Mobile raster apps treat text and shapes as flattened or limited raster stamps. | Selecting a vector/text layer morphs the floating top bar contextually to show **Fill / Stroke / Node Edit / Alignment** icons—no permanent vector docker clutter. Reuse `plugins/dockers/textproperties`'s existing QML foundation (44 `.qml` files) as a bottom sheet. |
| **3. Color-Managed Proofing & Deep Color Spaces (CMYK, LAB, 16/32-bit float, HDR)** | Mobile illustration apps stick mostly to sRGB/P3 8-bit raster canvases. | Place a clean **Color Profile & Soft Proof** pill inside **Actions → Canvas** with a one-tap **Gamut Warning / Soft Proof** toggle; keep ICC/bit-depth pickers tucked behind an "Advanced" disclosure in the **New Canvas** sheet. |
| **4. Multi-Engine Brush Architecture (15+ Engines)** | Standard mobile apps run a single unified brush shader/engine. | Keep the streamlined 2-column **Brush Library** for browsing; inside **Brush Studio**, display only the relevant tab group for the *active* engine (backed by existing `lager::` paintop models in `plugins/paintops/libpaintop` [94 files]), hiding irrelevant parameters automatically. |
| **5. Full 2D Frame-by-Frame Animation Timeline** | Most streamlined drawing apps omit full animation or split it into a separate app. | Add a **collapsible Animation Bar** anchored to the bottom edge (toggled from Actions or a 1-tap icon): horizontal filmstrip with large touchable keyframe cells, big Play/Pause + Prev/Next Frame buttons, and a slide-up **Onion Skin** slider drawer. |
| **6. Full Transform Mask & Mesh / Cage Deform** | Mobile apps usually offer only basic Uniform/Freeform/Distort/Warp transforms. | Keep Transform as a single top-bar icon that opens a **bottom pill bar**: `Freeform · Distort · Warp · Cage · Mesh · Liquify`, plus an explicit **Non-Destructive (Transform Mask)** toggle beside Apply/Cancel. |
| **7. Advanced Layer Types (Clone, File, Group Pass-Through, Colorize Mask)** | Typically limited to raster layers and basic groups/clipping. | In the **Layers Drawer** `+` menu, group standard **Paint / Group** at the top and a compact **Smart Layers** section (`Filter`, `Clone`, `Vector`, `Colorize Mask`). For **Colorize Mask**, show a single floating **Update / Convert to Paint** pill on canvas while editing. |
| **8. Built-In Multibrush / Mirror / Perspective Assistants** | Usually limited to basic 2D symmetry guides (Vertical, Horizontal, Quadrant, Radial). | Expose Krita's **Assistants** (Vanishing Point, Fisheye, Curvilinear, Ellipse, Parallel Ruler) from **Actions → Drawing Guides** with a **Snap Strength** toggle and large circular touch drag handles directly on canvas. |
| **9. Python Scripting / Custom Automation** | Mobile drawing apps rarely expose a real scripting engine. | Surface an optional **Quick Scripts / Macros** tab inside the **Radial Quick Menu** or **Actions** popover so users can pin custom Python/action automations as one-tap touch buttons. |
| **10. Pop-Up Palette (Radial Favorite Ring)** | Streamlined mobile apps rely on rectangular popovers; Krita already has a native radial palette. | Rebuild `KisPopupPalette` (`libs/ui/kis_popup_palette.h`) in QML as a customizable thumb/stylus radial menu combining favorite brushes, color disc, and one-tap actions right where the stylus lands. |

---

## 7. Design Principle: Progressive Disclosure

- On launch and during everyday sketching, `krita-anima` stays **clean, fast, and uncluttered** (canvas-first chrome, transient popovers, touch-sized controls).
- One tap deeper—inside contextual bottom pills, smart layer sheets, and engine-aware brush drawers—artists unlock **100% of Krita's desktop-grade engine** without ever fighting a shrunk Qt Widgets dialog.

---

## 8. v1.0.0 Core UI Complete (Implemented in `org.krita.components`, Qt 6)

All 10 core v1.0.0 screens/overlays are implemented on `feat/v1-core-ui-complete`:
1. **`TopBar.qml` + `KisTopBarFacade`** — Left cluster (Gallery, Actions, Adjustments, Selection, Transform) and Right cluster (Brush, Smudge, Eraser, Layers, Active Color dot).
2. **`ActionsPopover.qml` + `KisActionsFacade`** — Canvas, Share/Export (`PNG`, `JPG`, `PSD`, `KRA`), and Prefs tabs.
3. **`AdjustmentsPopover.qml` + `KisAdjustmentsFacade`** — Core adjustments + live bottom slider bar + `Filter Layer` non-destructive toggle.
4. **`SelectionBar.qml` + `KisSelectionBarFacade`** — Contextual bottom pill (Free, Rect, Ellipse, Auto, Invert, Feather, Copy, Cut, Paste, Clear, Done).
5. **`TransformBar.qml` + `KisTransformBarFacade`** — Contextual bottom pill (Freeform, Uniform, Distort, Warp, Cage/Mesh, Mask toggle, Flip H/V, Reset, Cancel, Apply).
6. **`LayersDrawer.qml` + `KisLayersDrawerModel`** — Swipe-left quick actions (`Lock`, `Dup`, `Del`), Alpha Lock toggle, inline Blend Mode picker, `+` Smart Layer menu (`Paint`, `Group`, `Filter Layer`, `Vector Layer`, `Clone Layer`, `Colorize Mask`).
7. **`ColorDropOverlay.qml`** — Top-center live threshold bar (`0–100%`).
8. **`StatusToast.qml`** — Non-blocking transient feedback pill.
9. **`PhoneBottomBar.qml`** — Compact (`< 600dp`) bottom thumb toolbar.
10. **`AnimaCanvasShell.qml`** — Root pass-through QML orchestrator combining all v1.0.0 chrome, drawers, bars, and Phase 4 popovers.

*Explicitly deferred to v2.0.0:* 3-mode studio switcher, animation filmstrip bar, comic panel tools, cloud sync, and brush engine rewrites.


