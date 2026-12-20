# `krita-anima` Testing, Verification & QA Plan

> **Purpose:** Deterministic verification procedures, static checks, performance gates, and manual QA matrices for every milestone in [`MILESTONES.md`](MILESTONES.md).

---

## 1. Build & Static Checks

### 1.1 Qt 6 Android Build Verification (Phase 1+)
```bash
# Configure with Qt 6 for Android (adjust paths to local SDK/NDK/Qt6 install)
cmake -B build-android-qt6 -S . \
  -DQT_MAJOR_VERSION=6 \
  -DCMAKE_BUILD_TYPE=Release \
  -DANDROID_ABI=arm64-v8a \
  -DANDROID_PLATFORM=android-24

cmake --build build-android-qt6 --parallel
```
- Verify Gradle packaging completes with AGP `8.12.0`, `buildToolsVersion "36.0.0"`, `ndkVersion "27.3.13750724"`, `targetSdkVersion 36`, `minSdkVersion 24`.

### 1.2 Zero Qt 5 Android Binding Check (Phase 1 Exit Check)
```bash
rg -n "org\.qtproject\.qt5\.android|qt5AndroidDir" packaging/android/ libs/
```
- **Pass:** 0 matches.

### 1.3 Deprecated Android Config Check (Phase 1 Exit Check)
```bash
rg -n "renderScript|WRITE_EXTERNAL_STORAGE|densityAdjustment" packaging/android/ libs/ui/
```
- **Pass:** `renderScript` removed from `build.gradle`; `WRITE_EXTERNAL_STORAGE` removed or scoped with explicit justification; `QPlatformScreen::densityAdjustment` private header dependency removed from `libs/ui/KisAndroidScaling.cpp`.

### 1.4 Engine `QtWidgets` Decoupling Audit (Phase 3 Exit Check)
```bash
rg -n "Qt::Widgets|Qt\$\{QT_MAJOR_VERSION\}::Widgets|kritawidgets|kritawidgetutils|WidgetsAddons" \
  libs/command/CMakeLists.txt \
  libs/resources/CMakeLists.txt \
  libs/flake/CMakeLists.txt \
  libs/image/CMakeLists.txt
```
- **Pass:** 0 `PUBLIC` (and ideally 0 `PRIVATE`) widget-library links in `kritacommand`, `kritaresources`, `kritaflake`, and `kritaimage`.

### 1.5 Spec & Hygiene Check
- Confirm all new files include a valid SPDX license header (`SPDX-License-Identifier: GPL-3.0-or-later` or matching file convention).
- Confirm no unintended modifications outside the active milestone scope (`git status`, `git diff --stat`).

### 1.6 UI Gates & 3-File Control Contract (run after every UI/token change)

```powershell
python krita-anima-figma/scripts/sync-figma-tokens.py --check   # G1 token single-source
python krita-anima-figma/scripts/check-ui-parity.py             # G2 hex/icons/styling/hit targets
"C:\Program Files\Git\bin\bash.exe" krita-anima-figma/scripts/upstream-check.sh  # G3 Qt6 gating/leakage
python krita-anima-figma/scripts/check-facade-contract.py       # G4 QML <-> MockData <-> C++ facades
```

All four must exit `0` (G2 warnings — unlisted hex, sub-44 targets — are triage
items, not blockers; drive them to zero before closing a UI batch). When adding
a new interactive control, follow the contract in [`AGENTS.md`](../AGENTS.md):
QML null-safe `facade` property → identically named `MockData.qml` mirror
(test in `auto-preview.bat` first) → matching `Kis*Facade.{h,cpp}` inside the
Qt 6 CMake block + `FACADE_TO_CLASS` entry in `check-facade-contract.py`.

### 1.7 Unwired MockData Controls — Qt 6 Integration Watchlist

MockData mirrors that currently have **no C++ counterpart** (fine in preview,
must be wired or removed during real integration):

| MockData member | Role today | C++ follow-up |
| :--- | :--- | :--- |
| `toastHandler` | JS function stub logging `[Toast] …` for `StatusToast` | Replace with a real notification bridge (e.g. invokable on `KisActionsFacade`) that forwards to the platform toast/snackbar path |
| `canvasPresets` | Static preset list feeding `GalleryScreen` mock data | Fold into `KisGalleryModel` (recent-projects / preset provider) — no separate facade |

Also tracked for the same integration pass:

- **Property-level parity:** G4 verifies facade *names*; during C++ wiring,
  diff each consumer's used properties/signals/invokables against the matching
  `Kis*Facade.h` member by member (aliases like `menuFacade` →
  `radialMenuFacade` are resolved by G4, keep them updated).
- **Batch 15 additions awaiting host connections:** `KisActionsFacade::
  sigSaveRequested` / `sigRotateCanvasRequested(degrees)`,
  `KisLayersDrawerModel::sigToggleInheritAlphaRequested` + `inheritAlpha`
  role (currently `false` placeholder like `alphaLocked`) + new `addLayer`
  mask types `paint_mask|filter_mask|transform_mask`,
  `KisAnimationTimelineFacade::sigDeleteFrameRequested` /
  `deleteCurrentFrame()` (local frame list + guard at 1 frame). UI entries:
  brush chip (TopBar + PhoneBottomBar + ActionsPopover), Save (both popover
  tabs + `Ctrl+S`), phone Undo/Redo + size/opacity quick sheet +
  Select/Transform rows, canvas-only Exit pill, α↧ Inherit row button,
  timeline ⌫ button, Contig selection chip.
- **Batch 16 additions awaiting host connections:** `KisComicPagesModel`
  (`sigPageAdded/sigPageDeleted/sigPageMoved/sigPageSelected/
  sigReadingOrderRequested`), `KisComicDialogueModel`
  (`sigBalloonAdded/sigEntryRemoved/sigEntryEdited/sigFontSizeRequested/
  sigReadingOrderRequested`), `KisPerspectiveFacade`
  (`sigPresetRequested/sigResetGuidesRequested` — bridge to the desktop
  Perspective Assistant / KisGridSettingsInterface). UI entries: Pages &
  Dialogue buttons (TopBar + PhoneBottomBar, Comic Mode only), Perspective
  buttons in ComicModePill + ToolOptionsPopover. **MockLauncher.qml still
  binds only the pre-Batch-16 facades** — pass `comicPagesModel`,
  `comicDialogueModel`, `perspectiveFacade` from MockData when comic drawers
  are needed in the launcher preview (verified via offscreen probe instead).
- **Batch 17 consolidation (no new host signals):** presentational extraction
  mirroring Figma `01_Components` nodes 20:16/20:18/20:23 — `DrawerShell.qml`
  now backs LayersDrawer (340dp, pinned-aware), ComicPagesDrawer and
  ComicDialogueDrawer (280dp) with one scaffold; `ReadingOrderToggle.qml`
  powers the Pages header (full LTR|RTL) and Dialogue sort arrow (compact);
  `FloatingSurface.qml` is the chrome of StatusToast, the canvas-only Exit
  pill and the phone brush mini-sheet popup. Icon-manifest dedupe: timeline
  delete renders `trash` (fallback `⌫`), `rotate-ccw` = mirrored `rotate-cw`
  → author 8 Batch-14 SVGs, not 10. All three components added to
  `ANIMA_QML_NAMES` in BOTH check scripts (34 entries) and to the Qt 6 QML
  source list; zero new tokens, zero MockData changes (purely presentational
  by design, so G4 facade count stays 23).
- **Export visibility (Batch 13 audit):** `kritaqmlcomponents` has no export
  header; keep libs/ui wiring QML-engine-side (`QQmlComponent` / context
  properties). Direct C++ instantiation requires
  `generate_export_header` + `QT_EXPORT_CLASS` **and** breaking the
  `kritaqmlcomponents → kritaui` dependency to avoid a DLL cycle — see
  `FIGMA_MCP_SETUP.md` / Batch 13 notes.

---

## 2. MVP Go/No-Go Performance Gate (End of Phase 2)

Test on at least **one physical Android tablet** (with active stylus) and **one Android phone / compact emulator** running the Phase 2 vertical slice (Gallery + Floating Edge Thumb Sidebar + Layers Drawer) over `KisOpenGLCanvas2`:

| Metric | Target (Go) | Action if Failed (No-Go) |
| :--- | :--- | :--- |
| **GLES3 Frame Pacing** | Smooth `60 fps` (or display refresh) while panning/zooming/painting with sidebar visible; no visible flicker or torn frames | Move `KisOpenGLCanvasRenderer` into a Qt 6 Qt Quick scene/underlay before Phase 4 |
| **Touch-to-Ink / Stylus Latency** | No measurable regression vs. Phase 1 baseline build (`KisOpenGLCanvas2` alone) | Profile `QQuickWidget` overdraw and disable blur/opacity layers during active strokes |
| **Memory Footprint** | Delta `< 60 MB` RSS with Gallery + Sidebar + Layers Drawer loaded vs. baseline canvas | Lazy-load drawer thumbnails and release QML image caches on dismiss |
| **Input Routing & Z-Order** | Taps on empty canvas gaps always reach `KisOpenGLCanvas2`; sidebar drags never leak into canvas strokes; popovers always render above GL surface | Audit hit-test masks and `Qt::WA_*` flags, or switch to unified Qt Quick scene graph |
| **Cold Start & Save Safety** | Gallery opens cleanly; leaving to Gallery or backgrounding (`onPause`) triggers `DocumentSaverService` without crash | Check `adb logcat -s krita.MainActivity Qt` |

---

## 3. Gesture & Stylus QA Matrix

Run on physical touch + active stylus hardware after Phase 2 and again after Phase 4:

| Test Case | Steps | Expected Result | Pass / Fail |
| :--- | :--- | :--- | :--- |
| **2-Finger Tap Undo** | Paint 2 strokes, tap canvas with 2 fingers | Last stroke undone immediately; no stray dot painted | `[ ]` |
| **3-Finger Tap Redo** | After undo, tap canvas with 3 fingers | Undone stroke restored; no stray dot painted | `[ ]` |
| **4-Finger Tap Focus Mode** | Tap canvas with 4 fingers twice | Toggles Canvas-Only / Fullscreen Focus Mode (hides/restores floating bar & sidebar) | `[ ]` |
| **Pinch / Pan / Rotate** | 2-finger pinch, twist, and drag continuously | Fluid zoom/rotate/pan; no jitter or jumped canvas transform | `[ ]` |
| **Palm Rejection** | Rest palm on glass while sketching continuous stylus strokes | Zero stray finger marks; stroke stays unbroken (`KisInputEventsEater::tabletIsInProximity`) | `[ ]` |
| **Stylus vs. Touch Mode** | Alternate stylus draw and 2-finger pan rapidly | Stylus always draws; 2-finger touch always navigates | `[ ]` |
| **1-Finger Hold Eyedropper** | Press and hold 1 finger on canvas color (`OneFingerHold`) | Magnified loupe appears offset *above* finger (not occluded); samples accurate color on release | `[ ]` |
| **Chrome Hit-Testing** | Drag Size/Opacity sliders and tap Undo/Redo/Eyedropper | Controls respond cleanly without triggering underlying canvas strokes | `[ ]` |
| **Popover Auto-Dismiss** | Open Layers Drawer / Brush / Color popover, then touch canvas with stylus | Unpinned popover dismisses immediately; stylus stroke begins cleanly | `[ ]` |
| **Pinned Mini-Palette** | Detach Color mini-palette and paint nearby | Mini-palette stays visible, draggable, and never blocks strokes outside its bounds | `[ ]` |
| **Shape Snapping (Phase 5)** | Draw freehand line/circle/rectangle and hold stylus still at end | Stroke previews snapped geometry; releasing commits single undoable shape | `[ ]` |

---

## 4. Responsive Layout & Accessibility Checklist

- [ ] **Minimum Hit Targets:** Every interactive button, layer action, and slider thumb measures `>= 44dp` (primary toolbar actions `>= 48dp`).
- [ ] **Sidebar Flip:** Switching edge thumb sidebar between Left and Right mirrors padding, alignment, and numeric badge placement cleanly.
- [ ] **Tablet Breakpoint (`>= 600dp`):** Floating top bar + edge thumb sidebar + anchored popovers render without clipping in both portrait and landscape.
- [ ] **Phone Breakpoint (`< 600dp`):** Compact bottom thumb toolbar + swipe-down bottom sheets render cleanly with no desktop chrome overflow.
- [ ] **System Insets & Cutouts:** No chrome overlaps status bar, gesture navigation bar, or display camera cutout.
- [ ] **DPR Scaling (No Private-Header Hack):** Interface scales correctly across low/medium/high density screens using standard Qt 6 DPR metrics.
- [ ] **Dark-Mode Contrast:** Active tool indicator, text labels, and numeric badges remain legible over both bright white and deep black canvases.

---

## 5. Per-Milestone Exit Criteria

| Milestone | Required Exit Checks |
| :--- | :--- |
| **Phase 0** | `specs-krita-anima/{MILESTONES,UI_SPEC,TESTING}.md` exist, accurately match repo state, and are pushed to `origin main`. |
| **Phase 1** | Sections 1.1, 1.2, and 1.3 pass; `README.android.md` updated; app boots on Android device/emulator under Qt 6. |
| **Phase 2** | All 3 MVP components functional on Android; Section 2 Go/No-Go gate documented as **Go** (or remediation task opened to move `KisOpenGLCanvasRenderer` to Qt Quick scene). |
| **Phase 3** | Section 1.4 passes; full desktop + Android build and existing unit tests stay green. |
| **Phase 4** | Brush Library & Studio, Color Studio + mini-palette, QML Radial Quick Menu, and `OneFingerHold` loupe complete; Section 3 QA Matrix passes (except Phase 5 shape snapping). |
| **Phase 5** | Section 4 checklist passes on both tablet and phone form factors; `<supports-screens>` enables normal/small screens; SAF zero-copy URI handling replaces `KisAndroidFileProxy` cloning; draw-and-hold shape snapping passes Section 3 test case. |

---

## Phase 0 Baseline Snapshot (`2026-12-19`, tag `pre-refactor-baseline` at `6480b9f`)

Exact read-only counts recorded before Phase 1 modifications:

| Metric | Baseline Value | Location / Detail |
| :--- | :--- | :--- |
| **`QT_MAJOR_VERSION` default** | `5` (`"5.4.0-prealpha"`) | `CMakeLists.txt:140, 476` (Qt 6 branch: `CMakeLists.txt:134, 473`, `"6.1.0-prealpha"`) |
| **`org.qtproject.qt5.android` refs** | **10** (across 5 files) | `MainActivity.java` (4: lines 38, 39, 252, 263), `ConfigsManager.java` (2: lines 25, 26), `AndroidManifest.xml` (2: lines 7, 140), `DonationHelper.java` (1: line 26), `proguard-rules.pro` (1: line 8) |
| **`Q_OS_ANDROID` in `libs/ui/`** | **169** occurrences | Concentrated in `KisDlgAnimationRenderer.cpp` (32), `KisMainWindow.cpp` (20), `KisApplication.cpp` (15) |
| **`lager::` files in `libs/` + `plugins/`** | **237** files | Concentrated in `plugins/paintops/libpaintop` (94), `libs/flake/text` (20), paintops, `libs/ui/dialogs` (7) |
| **`PUBLIC` widget links — `libs/image`** | `kritawidgets`, `kritawidgetutils` | `libs/image/CMakeLists.txt` (`kritalibbrush` inherits transitively) |
| **`PUBLIC` widget links — `libs/flake`** | `kritawidgetutils`, `KF${KF_MAJOR}::WidgetsAddons` | `libs/flake/CMakeLists.txt` (also `PRIVATE` `Qt${QT_MAJOR_VERSION}::OpenGLWidgets`) |
| **`PUBLIC` widget links — `libs/resources`** | `Qt${QT_MAJOR_VERSION}::Widgets` | `libs/resources/CMakeLists.txt` |
| **`PUBLIC` widget links — `libs/command`** | `kritawidgetutils`, `Qt${QT_MAJOR_VERSION}::Widgets` | `libs/command/CMakeLists.txt` |
| **`<supports-screens>`** | Tablet-only (`normalScreens="false"`, `smallScreens="false"`) | `packaging/android/apk/AndroidManifest.xml:149-153` (`xlargeScreens="true"`, `largeScreens="true"`) |
| **`WRITE_EXTERNAL_STORAGE`** | Present | `packaging/android/apk/AndroidManifest.xml:161` |
| **`renderScript`** | Enabled (`renderScript true`) | `packaging/android/apk/build.gradle:230` |

---

## Phase 1 Static Check Results (`2026-12-19`, branch `phase-1/android-qt6-migration`)

| Check | Command / Scope | Result |
| :--- | :--- | :--- |
| **`org.qtproject.qt5.android` in `packaging/android/`** | `rg -n "org\.qtproject\.qt5\.android" packaging/android/` | **PASS — 0 matches** (down from 10 across 5 files) |
| **`renderScript` in `build.gradle`** | `rg -n "renderScript\|renderscript" packaging/android/apk/build.gradle` | **PASS — 0 matches** |
| **`QPlatformScreen::densityAdjustment` on Qt 6** | `libs/ui/KisAndroidScaling.cpp:13,148` | **PASS** — gated behind `QT_VERSION < QT_VERSION_CHECK(6, 0, 0) && defined(KRITA_QT_HAS_ANDROID_QPLATFORMSCREEN_DENSITY_ADJUSTMENT)` |
| **`WRITE_EXTERNAL_STORAGE`** | `packaging/android/apk/AndroidManifest.xml:161` | **PASS** — scoped with `android:maxSdkVersion="28"` |
| **Android `QT_MAJOR_VERSION` default** | `CMakeLists.txt:472-477` | **PASS** — defaults to `6` when `ANDROID` is set and `QT_MAJOR_VERSION` is not overridden to `5` |
| **Follow-up C++ JNI refs (`libs/`)** | `rg -n "qtproject/qt5/android" libs/` | **7 remaining** (guarded Qt 5 fallback in `KisAndroidScaling.cpp:198`; unmigrated calls in `KisAndroidUtils.cpp` [3], `KisAndroidExitInfo.cpp` [1], `KisMainWindow.cpp` [1], `KisAndroidMediaEncoderRunnable.cpp` [1]) |
| **Full Qt 6 Android SDK/NDK build** | Not run in this container | **Pending** — requires Qt 6 for Android + NDK `27.3.13750724` + SDK `36` environment |

---

## Phase 2 MVP Verification (`2026-12-19`, branch `phase-2/mvp-vertical-slice`)

### Implemented Vertical Slice (`org.krita.components`)
1. **Gallery / Welcome Screen:** `KisGalleryModel.{h,cpp}` + `qml/GalleryScreen.qml` (responsive `< 600dp` Phone / `>= 600dp` Tablet grid, `+` New Canvas preset sheet). Legacy `KisWelcomePageWidget` kept intact as fallback.
2. **Floating Edge Thumb Sidebar:** `KisThumbSidebarFacade.{h,cpp}` + `qml/ThumbSidebar.qml` (vertical Brush Size & Opacity sliders with live drag badges, `48dp` Eyedropper button, Undo/Redo, flippable Left/Right edge). `KisOpenGLCanvasRenderer` untouched.
3. **Auto-Dismissing Layers Drawer:** `KisLayersDrawerModel.{h,cpp}` + `qml/LayersDrawer.qml` (wraps `KisNodeModel`, visibility toggle, selection, drag-to-reorder signal, inline opacity slider, thumbnail accessor, `dismissOnCanvasTouch()`).

### Device Verification Checklist (Go/No-Go Gate)
- [ ] **GLES3 Frame Pacing:** Verify steady `60 fps` (or display refresh) while painting/panning/zooming with `ThumbSidebar.qml` active over `KisOpenGLCanvas2`.
- [ ] **Touch & Stylus Pass-Through:** Confirm taps/strokes outside `chromePanel` reach `KisOpenGLCanvas2` with zero lost events or z-ordering flicker.
- [ ] **Live `KisNodeModel` Sync:** Verify layer selection, visibility toggle, and inline opacity slider updates reflect immediately on canvas.
- [ ] **Auto-Dismiss:** Confirm `LayersDrawer.qml` dismisses immediately on stylus canvas touch outside the drawer.
- [ ] **Touch Target Audit:** All interactive controls use `>= 44dp` (`48dp` for Gallery `+` button, preset rows, and Thumb Sidebar buttons/sliders).
- [ ] **Environment Build Note:** Full Qt 6 Android CMake/Gradle compile not run in this container (Qt 6 SDK/NDK not pre-installed).

---

## Phase 3 — PR #1 Verification (`kritaresources`, `2026-12-19`, branch `phase-3/decouple-kritaresources`)

| Check | Command / Scope | Result |
| :--- | :--- | :--- |
| **No `QMessageBox` / `QApplication` / `Qt::Widgets`** | `rg -n "QMessageBox\|#include\s*<QApplication>\|Qt::Widgets\|Qt\\\$\{QT_MAJOR_VERSION\}::Widgets" libs/resources/` | **PASS — 0 matches** |
| **CMake link removal** | `libs/resources/CMakeLists.txt` | **PASS** — `Qt${QT_MAJOR_VERSION}::Widgets` removed from `PUBLIC` link libraries |
| **Headless error handling** | `libs/resources/KisResourceCacheDb.cpp:352` | **PASS** — `QMessageBox::critical(...)` replaced with `qCritical().noquote()` |
| **Dead includes removed** | `KisResourceLocator.cpp`, `KoResourceBundle.cpp` | **PASS** — 2 unused `#include <QMessageBox>` lines deleted |
| **QCoreApplication swap** | `KisResourceStorage.cpp`, `KisResourceLoaderRegistry.cpp`, `KoResourceServer.h`, `KisResourceLocator.cpp`, `KisRequiredResourcesOperators.cpp` | **PASS** — 5 `#include <QApplication>` replaced with `#include <QCoreApplication>` |

---

## Phase 3 — PR #2 Verification (`kritacommand`, `2026-12-19`, branch `phase-3/decouple-kritacommand`)

| Check | Command / Scope | Result |
| :--- | :--- | :--- |
| **No `kactioncollection` / `kstandardaction` / `KoIcon` / `kritawidgetutils` code** | `rg -n "kactioncollection\|kstandardaction\|KoIcon\|KStandardShortcut\|kritawidgetutils" libs/command/` | **PASS — 0 code/CMake matches** (1 explanatory comment in `kundo2stack.h:249`) |
| **`KisKActionCollection` overloads removed** | `libs/command/kundo2stack.{h,cpp}` | **PASS** — 0 external callers in `libs/`, `plugins/`, `krita/`; `KisKUndoActions` already exists in `libs/widgetutils/xmlgui/kundoactions.h` |
| **CMake link update** | `libs/command/CMakeLists.txt` | **PASS** — `kritawidgetutils` replaced with `kritaglobal`; `Qt6::Gui` linked on Qt 6, `Qt5::Widgets` gated strictly behind `if (QT_MAJOR_VERSION STREQUAL "5")` |

---

## Phase 3 — PR #3 Verification (`kritaimage`, `2026-12-19`, branch `phase-3/decouple-kritaimage`)

| Check | Command / Scope | Result |
| :--- | :--- | :--- |
| **Non-test `#include <QApplication>`** | `libs/image/` (excluding `tests/`) | **PASS — 0 matches** (8 files swapped to `<QCoreApplication>`) |
| **`KisWidgetConnectionUtils` / `kritawidgets`** | `libs/image/` (excluding `tests/`) | **PASS — 0 matches** (`kis_hdr_metadata_models.{h,cpp}` moved to `libs/ui/dialogs/`, `kritawidgets` removed from `libs/image/CMakeLists.txt`) |
| **Dead include removed** | `libs/image/filter/kis_filter_configuration.cc` | **PASS** — unused `#include "kis_config_widget.h"` deleted |
| **Follow-up (PR #3b)** | `libs/image/` (`kritawidgetutils` / `QWidget`) | **12 files remaining**: `kis_config_widget.h:10` (inherited by `brushengine/kis_paintop_config_widget.h`) + 11 layer/mask `<KoIcon.h>` includes |

---

## Phase 3 — PR #3b Verification (`kritaimage`, `2026-12-19`, branch `phase-3/decouple-kritaimage-b`)

| Check | Command / Scope | Result |
| :--- | :--- | :--- |
| **`<KoIcon.h>` in `libs/image/` (non-test)** | `rg -n "<KoIcon\.h>" libs/image/ --glob '!tests/**'` | **PASS — 0 matches** (11 redundant includes removed) |
| **Remaining `KisIconUtils` / `<kis_icon.h>`** | `libs/image/` (non-test) | 10 layer/mask `icon()` overrides + `kis_layer_properties_icons.cpp` (15 calls) + `kis_colorize_mask.cpp:483` + `kis_external_layer_iface.h:33` + `kis_base_node.cpp:11` (tracked to preserve theme icon loading) |
| **`KisConfigWidget` / `KisPaintOpConfigWidget` ripple** | `rg -l "KisConfigWidget\|kis_config_widget\.h" libs/ plugins/` | **217 files** (`KisPaintOpConfigWidget`: **16 files**) — intentionally kept in place for compiler-verified follow-up PR |
| **`kritawidgetutils` in `libs/image/CMakeLists.txt`** | `libs/image/CMakeLists.txt:391` | Retained strictly for remaining `KisIconUtils` + `KisConfigWidget` follow-up |

---

## Phase 3 — PR #4 Verification (`kritaflake`, `2026-12-19`, branch `phase-3/decouple-kritaflake`)

| Check | Command / Scope | Result |
| :--- | :--- | :--- |
| **`OpenGLWidgets` in `libs/flake/CMakeLists.txt`** | `rg -n "OpenGLWidgets" libs/flake/CMakeLists.txt` | **PASS — 0 matches** (unused `PRIVATE` link removed) |
| **Non-test `#include <QApplication>`** | `rg -n "#include\s*<QApplication>" libs/flake/ --glob '!tests/**'` | **PASS — 0 matches** (2 deleted, 2 → `<QCoreApplication>`, 4 → `<QGuiApplication>` + `QStyleHints`) |
| **Active `QOpenGLWidget` in `libs/flake/` (non-test)** | `rg -n "QOpenGLWidget" libs/flake/ --glob '!tests/**'` | **PASS — 0 code matches** (1 docstring comment at `KoCanvasController.h:51`) |
| **Compiler-verified follow-ups** | `libs/flake/` (`kritawidgetutils` / `KF::WidgetsAddons`) | `KisKActionCollection` (8 files), `KPageDialog` (`KoShapeController.cpp`), `KisIconUtils` (3 files), `KoShapeConfigWidgetBase` (22 files) |

---

## Phase 4 QML UI Verification (`2026-12-19`, branch `phase-4/touch-first-qml-ui`)

### Implemented Qt 6 Components (`org.krita.components`, Qt 5 unaffected)
1. `KisBrushLibraryModel.{h,cpp}` + `qml/BrushLibraryPopover.qml` — Two-column Brush Library + compact tabbed Studio drawer (`Stroke Path`, `Stabilization`, `Dynamics`, `Grain`, `Shape`).
2. `KisColorStudioFacade.{h,cpp}` + `qml/ColorStudioPopover.qml` — `Disc`, `Square`, `Harmony`, `Palettes` tabs + detachable floating mini-palette (tablet/desktop) + swipe-down bottom sheet (phone).
3. `KisRadialMenuFacade.{h,cpp}` + `qml/RadialQuickMenu.qml` — 6 default customizable action slots (`flip_horizontal`, `alpha_lock`, `clear_layer`, `merge_down`, `copy_canvas`, `reference_toggle`) + inner favorite-brush ring.
4. `KisEyedropperLoupeFacade.{h,cpp}` + `qml/EyedropperLoupe.qml` — Offset circular split-ring loupe (new vs. previous color) with `beginSampling` / `updateSampling` / `commitSampling` / `cancelSampling` hooks.

### Runtime QA Checklist (Pending Qt 6 Build)
- [ ] **Popover Auto-Dismiss:** Brush Library/Studio, Color Studio, and Radial Quick Menu all dismiss cleanly on outside stylus/canvas touch.
- [ ] **Eyedropper Loupe Offset:** Loupe renders clearly *above* the fingertip (`verticalOffsetDp = 76`) and compares new vs. previous colors accurately without intercepting touch events (`enabled: false`).
- [ ] **Radial Menu Slot Triggers:** All 6 default action slots and inner favorite-brush slots emit their signals and auto-close the menu.
- [ ] **Detachable Mini-Palette:** Only visible in expanded mode (`width >= 600dp`), drags cleanly, and swaps active foreground color.
- [ ] **Phone / Tablet Layouts:** Compact mode (`width < 600dp`) renders bottom-anchored sheets with swipe-down dismiss on Color Studio; all interactive controls `>= 44–48dp`.

---

## v1.0.0 Core UI Verification (`2026-12-19`, branch `feat/v1-core-ui-complete`)

- [ ] **`TopBar.qml`:** Left cluster (Gallery, Actions, Adjust, Select, Xform) and Right cluster (B, S, E, L, Active Color dot) trigger corresponding facades/popovers; middle gap passes events to canvas.
- [ ] **`ActionsPopover.qml`:** Canvas, Export (`PNG`, `JPG`, `PSD`, `KRA`), and Prefs tabs render cleanly and auto-dismiss on outside canvas touch.
- [ ] **`AdjustmentsPopover.qml`:** Selecting any adjustment opens the live bottom slider bar; `Filter Layer` toggle emits `asFilterLayer` accurately on Apply.
- [ ] **`SelectionBar.qml`:** Modes and actions emit cleanly; `Done` hides the floating pill.
- [ ] **`TransformBar.qml`:** Modes, `Mask` toggle, Flip H/V, Reset, Cancel, and Apply emit cleanly; `Apply`/`Cancel` hide the floating pill.
- [ ] **`LayersDrawer.qml`:** Swipe-left reveals `Lock`/`Dup`/`Del`; `+` opens Smart Layer menu (`Paint`, `Group`, `Filter Layer`, `Vector Layer`, `Clone Layer`, `Colorize Mask`); inline Blend Mode picker and Alpha Lock toggle work cleanly.
- [ ] **`PhoneBottomBar.qml`:** Displays only when `width < 600dp`; `TopBar` and `ThumbSidebar` hide automatically in compact mode.
- [ ] **`AnimaCanvasShell.qml`:** All 10 v1.0.0 components + Phase 4 popovers mount cleanly; `dismissAllPopovers()` dismisses every unpinned overlay; `showToast()` displays non-blocking pill toast.

---

## v1.0.0 UI Polish & Animations Pass (`2026-12-19`, branch `fix/v1-ui-polish-animations`)

| Check | Result |
| :--- | :--- |
| **Animations (`Behavior` / `NumberAnimation` / `Transition`)** | **PASS — 14 / 14** popovers, drawers, bars, and overlays (`TopBar`, `ThumbSidebar`, `PhoneBottomBar`, `LayersDrawer`, `BrushLibraryPopover`, `ColorStudioPopover`, `RadialQuickMenu`, `EyedropperLoupe`, `ActionsPopover`, `AdjustmentsPopover`, `SelectionBar`, `TransformBar`, `ColorDropOverlay`, `StatusToast`) |
| **Interactive touch targets (`>= 44dp`)** | **PASS — 0 violations** (`LayersDrawer` Slider/ComboBox/α Lock and `AdjustmentsPopover` Slider bumped to `44dp`) |
| **Compact phone swipe-down handles** | **PASS** — Standardized across `ColorStudioPopover`, `LayersDrawer`, `BrushLibraryPopover`, `ActionsPopover`, and `AdjustmentsPopover` |
| **2-finger swipe-right Alpha Lock gesture** | **PASS** — Added `MultiPointTouchArea` handler on `LayersDrawer.qml` layer rows |
| **Android phone screen support** | **PASS** — `packaging/android/apk/AndroidManifest.xml:152-153` flipped to `normalScreens="true"` and `smallScreens="true"` |

**Updated 38-Item Audit Scorecard:** **27 `PASS`** / **8 `PARTIAL`** / **3 `NOT IMPLEMENTED`** (remaining: live `KisOpenGLCanvas2` host wiring, live C++ `lager::` / ICC / thumbnail / eyedropper / color-drop hooks, draw-and-hold shape snapping, gallery drag-to-stack folders, and real Qt 6 / Android GLES3 build QA).

---

## v1.5.0 Parity Bridge & v2.0.0 Foundation (`2026-12-19`, branch `feat/v1.5-parity-and-v2-prep`, tag `v1.5.0-prep`)

| Component | Static Check | Status |
| :--- | :--- | :--- |
| **`KisLegacyDialogBridge.{h,cpp}`** | All 9 desktop dialog invokables/signals registered strictly inside Qt 6 CMake block; exposed in `ActionsPopover.qml` (`Prefs` tab, `44dp` rows) | **PASS** |
| **`KisToolOptionsFacade.{h,cpp}` + `ToolOptionsPopover.qml`** | Non-brush tool options (Shape, Gradient, Smart Patch, Assistant, Vector Path, Text), `enter:`/`exit:` transitions, phone swipe-down handle, `44dp` targets | **PASS** |
| **`KisStudioModeFacade.{h,cpp}`** | `StudioMode { Illustration = 0, Animation = 1, Comic = 2 }`, default `Illustration`, `v2ModesEnabled = false`, reserved `Loader` slots in `AnimaCanvasShell.qml` | **PASS** |
| **`AnimaBrushKeys.h`** | Reserved `anima/*` constants (`taperStartLength`, `taperEndLength`, `antiAliasingStep`, `postCorrection`) with desktop Krita fallback docstring | **PASS** |
| **`CloudSyncProvider.h`** | Pure abstract `QObject` interface (`SyncState { Offline, Synced, Syncing, Error }`), zero cloud/OAuth SDK links; hidden-by-default badge slot in `GalleryScreen.qml` | **PASS** |

---

## v1.7.0 Zero-Compile Desktop Preview (`2026-12-19`, branch `feat/v1.7-desktop-mock-preview`, tag `v1.7.0-preview`)

```bash
qml -style Basic -I krita-anima-figma/preview krita-anima-figma/preview/MockLauncher.qml
```

- **CMake Qt 6 Audit:** 51 QML refs, **0 duplicates**, **0 missing** QML/C++/H files in `qmlmodules/components/CMakeLists.txt`.
- **Figma MCP Config Audit:** `figma-mcp-config.json` contains `${FIGMA_ACCESS_TOKEN}` and `${FIGMA_FILE_KEY}` placeholders only (0 real `figd_` tokens).
- **Preview Viewports:** `Phone (390×844)` · `Tablet (1180×820)` · `Desktop (1536×864)` · `Gallery` & `Canvas Shell` modes.

---

## v1.7.5 Upstream Krita Sync Preparation (`2026-12-19`, branch `chore/v1.7.5-upstream-sync-prep`, tag `v1.7.5-sync-ready`)

```text
=== krita-anima Upstream Sync Boundary Check ===
PASS: All Anima QML/C++ entries are gated inside Qt 6 blocks
PASS: libs/resources/ has 0 QMessageBox / Qt::Widgets references
PASS: libs/command/ has 0 kritawidgetutils / kactioncollection code/CMake links
PASS: AndroidManifest.xml has normalScreens=true and smallScreens=true
PASS: krita-anima-figma/figma-mcp-config.json contains no real figd_ tokens
=== Summary: 5 passed, 0 failed ===
```

---

## v2.0.0 Track A — 3-Mode Studio (`2026-12-19`, branch `feat/v2.0-three-mode-studio`, tag `v2.0.0-alpha.1`)

- **Modes:** `Illustration` (default) · `Animation` (Filmstrip Timeline + Onion Skin popover + `ThumbSidebar` transport swap) · `Comic` (Contextual pill: Panel Cut, Node Edit, Balloon, Halftone, Assistants toggle, Colorize Mask Update/Convert).
- **Flags:** `AnimaFeatureFlags::kDefaultEnableV2Modes = true` and `KisStudioModeFacade::m_v2ModesEnabled = true`.
- **Static Checks:** `upstream-check.sh` **5/5 PASS**, all new interactive controls `>= 44dp`, all new QML files have `Behavior`/`Transition` animations.
- **Desktop Preview:**
  ```bash
  qml -style Basic -I krita-anima-figma/preview krita-anima-figma/preview/MockLauncher.qml
  ```

---

## v2.0.0-alpha.2 Track A Bugfix & Usability Pass (`2026-12-19`, branch `feat/v2.0-three-mode-studio`, tag `v2.0.0-alpha.2`)

Resolved all 13 findings from the read-only Track A audit plus 3 `MockData.qml` parity gaps:

- **Bottom-chrome collisions & mutual exclusion:** Added `activeModeDockHeight` + `contextualBottomMargin` in `AnimaCanvasShell.qml` (accounts for `PhoneBottomBar`, expanded/collapsed `AnimationTimelineDock`, and `ComicModePill`) and mutual exclusion between `SelectionBar` and `TransformBar`.
- **Phone (`< 600dp`) 3-mode usability:** Added compact `phoneTopMicroBar` (`Gallery`, `Draw | Anim | Comic` pill, `Opts`, `Actions` → `KisLegacyDialogBridge`) and wired `studioModeFacade`, `timelineFacade`, and `comicFacade` into `PhoneBottomBar.qml`.
- **In-app `ToolOptionsPopover` reachability:** Added `Options` / `Opt` in `TopBar.qml`, `Opts` in `phoneTopMicroBar`, and `Tool Options…` in `ActionsPopover.qml` (`Canvas` tab).
- **Narrow-tablet `TopBar` (`600–720px`) & Comic states:** Added `isNarrowTablet` short labels (`width < 840`), wrapped `leftCluster` in a clipped horizontal `Flickable` constrained against `rightCluster`, fixed `T` (`Balloon`) and `Panels` active states, styled `F` / `+K` as action buttons, and moved `root.facade` guards per branch.
- **State leaks & transitions:** `studioModeFacade.activeModeChanged` calls `dismissAllPopovers()` (clearing `onionSkinOpen`); replaced instant `Loader.active` snaps with smooth `opacity`/`Translate` transitions (`150ms`, `Easing.OutCubic`).
- **Timeline duplicate & Onion Skin clamping:** Extracted `insertFrameAt(...)` in `KisAnimationTimelineFacade.{h,cpp}` and `MockData.qml` (preserves `isKey`/`holdSpan`, emits only `sigDuplicateFrameRequested`), clamped `onionPastFrames`/`onionFutureFrames` to `0..6` in `AnimationTimelineDock.qml` and `MockData.qml`, and persisted `toolOptionsFacade.updateOption` mutations in `MockData.qml`.
- **Hygiene:** Updated `KisStudioModeFacade.h` doc comment and bumped `MockLauncher.qml` title to `v2.0.0-alpha.2`.

---

## UI Scale Setting Verification (`75%` – `150%`, default `100%`)

- **Persistence:** `KisActionsFacade::uiScale` (`Q_PROPERTY(double uiScale ...)`) clamps to `0.75..1.50` and persists under `QSettings` key `"anima/uiScale"`; mirrored in `MockData.qml` (`actionsFacade.uiScale` + `setUiScale(val)`).
- **Presets & Slider:** `ActionsPopover.qml` (`Prefs` tab) exposes live readout label, `Slider` (`0.75`–`1.50`, `stepSize: 0.05`, `implicitHeight: 44`), and 4 quick-tap preset pills (`75%`, `100%`, `125%`, `150%`, all `>= 44dp`).
- **Shell-Wide Scaling & Touch Safety:** `AnimaCanvasShell.qml` binds `uiScale`, factors it into `activeModeDockHeight` and `contextualBottomMargin`, and passes `uiScale` to `TopBar`, `PhoneBottomBar`, `ThumbSidebar`, `AnimationTimelineDock`, `ComicModePill`, `SelectionBar`, `TransformBar`, and `ActionsPopover` — clamping all interactive touch targets via `Math.max(44, Math.round(base * uiScale))`.
- [ ] **Visual QA (`MockLauncher.qml`):** Verify no overlap or clipping across `75%`, `100%`, `125%`, and `150%` on Phone (`390×844`), Tablet (`1180×820`), and Desktop (`1536×864`).

---

## v2.0.0-alpha.3 Supreme UI Audit Fix Pass (`2026-12-19`, branch `feat/v2.0-three-mode-studio`, tag `v2.0.0-alpha.3`)

Resolved all 6 prioritized findings from the read-only Supreme End-to-End UI/UX Audit:

- **`TopBar.qml` dynamic heights:** Replaced fixed `implicitHeight: 56` and `leftCluster`/`rightCluster` `height: 52` with `root.minTouch + 12` / `root.minTouch + 8`, eliminating vertical button clipping at `uiScale = 1.50`.
- **`AnimaCanvasShell.qml` `topChromeClearance`:** Computed from scaled `TopBar` / `phoneTopMicroBar` height and bound to `ColorDropOverlay` and `StatusToast` so `uiScale = 1.50` never overlaps either overlay.
- **`AdjustmentsPopover.qml` bottom clearance & phone layout:** Bound active adjustment slider bar to `contextualBottomMargin`, added `uiScale`, and split the header across two rows on compact phones (`< 600dp`).
- **Shell-wide `uiScale` & `miniPalette` offset:** Propagated `uiScale` into `phoneTopMicroBar`, `LayersDrawer`, `BrushLibraryPopover`, `ColorStudioPopover`, `ToolOptionsPopover`, `RadialQuickMenu`, `EyedropperLoupe`, `ColorDropOverlay`, and `StatusToast`; offset detached `miniPalette` above `contextualBottomMargin`.
- **`GalleryScreen.qml` transition & `MockData.qml` parity:** Added `150ms` fade+scale `enter:`/`exit:` transitions on `presetPopup` and stubbed `layersModel.thumbnailForRow`, `colorFacade.setPaletteSwatches`, `radialMenuFacade.setActionSlots` / `setFavoriteBrushes`, and `toolOptionsFacade.setOptions`.
- **Hygiene:** Bumped `MockLauncher.qml` window title to `v2.0.0-alpha.3`.

---

## v2.0.0-beta.1-setup First-Run Setup Wizard (`2026-12-19`, branch `feat/v2.0-setup-wizard`, tag `v2.0.0-beta.1-setup`)

- **Persistence:** `KisSetupWizardFacade.{h,cpp}` persists completion under `QSettings("anima/setupCompleted")` (`nextStep()`, `prevStep()`, `skipWizard()`, `completeWizard()`, `resetWizard()`).
- **4-Step Flow (`SetupWizard.qml`):** Welcome → Default Studio Mode → Handedness & live UI Scale (`75%–150%`) → Input/Gestures & optional `/krita-anima` Cloud Sync notice (`150ms` `Easing.OutCubic` step transitions, `>= 44dp` targets even at `0.75x`, `< 600dp` phone responsive).
- **Re-entry:** `Re-run Setup Wizard` button in `ActionsPopover.qml` (`Prefs` tab) and live `Setup Wizard` toggle in `MockLauncher.qml`.
- [ ] **Runtime QA:** Verify first-run display when `anima/setupCompleted` is unset and smooth step transitions across Phone (`390×844`) and Tablet (`1180×820`).

---

## v2.0.0-rc.1-apk-ready Android APK Build Setup (`2026-12-19`, branch `chore/v2.0-apk-build-setup`, tag `v2.0.0-rc.1-apk-ready`)

- **Packaging verified:** `minSdkVersion 24`, `targetSdkVersion 36`, `buildToolsVersion "36.0.0"`, `ndkVersion "27.3.13750724"`, `<supports-screens>` all `"true"`.
- **Build helper:** `packaging/android/anima-build-apk.sh` (`bash -n` syntax verified; `--debug` / `--release`, env-var signing only, zero hardcoded secrets).
- **Docs & CI:** `specs-krita-anima/ANDROID_APK_BUILD.md` and manual `workflow_dispatch` template `.github/workflows/android-apk-draft.yml`.
- [ ] **Device Build QA:** Execute on a host with Qt 6 Android SDK/NDK `27.3.13750724`, install via `adb install -r`, and run GLES3 + stylus QA.

---

## v2.1.0-desktop-parity Desktop Capabilities QA (`2026-12-19`, branch `feat/v2.1-desktop-capabilities`, tag `v2.1.0-desktop-parity`)

- **Pinned Wide Panels:** `isDesktopWide` (`width >= 1280`) + `KisActionsFacade::pinDesktopPanels` (`QSettings` `"anima/pinDesktopPanels"`) keeps `LayersDrawer` and `BrushLibraryPopover` open on outside canvas clicks when enabled.
- **Keyboard Shortcuts (`DesktopShortcuts.qml`):**
  - [ ] `Ctrl+Z` (Undo) · `Ctrl+Shift+Z` / `Ctrl+Y` (Redo)
  - [ ] `B` (Brush) · `S` (Smudge) · `E` (Eraser) · `V` (Selection Bar) · `Ctrl+T` (Transform Bar)
  - [ ] `[` / `]` (Decrease / Increase brush size by 4) · `Tab` (Canvas-Only toggle)
  - [ ] `1` / `2` / `3` (Switch `Illustration` / `Animation` / `Comic`) · `Space` (Play/Pause in Animation mode)
- **Hover & Tooltips:** Verify `hoverEnabled` highlights and `ToolTip` hints (`400ms` delay) across `TopBar`, `ThumbSidebar`, `AnimationTimelineDock`, and `ComicModePill`.

---

## v2.5.0 Final Automated UI & Architecture Verification (`2026-12-19`, branch `chore/v2.5-backend-handoff`, tag `v2.5.0-handoff-ready`)

| Check | Result |
| :--- | :--- |
| **`upstream-check.sh`** | **PASS — 5 passed, 0 failed** |
| **All-QML Animation Check** | **PASS — 20/20** visual Anima QML views (`DesktopShortcuts.qml` is non-visual) |
| **Touch Targets (`< 44dp`)** | **PASS — 0 violations** |
| **Brace Balance (`{}`)** | **PASS — 21/21** Anima QML files |
| **CMake Qt 6 Gating & Refs** | **PASS** — 55 QML refs (0 duplicates, 0 missing); 59 C++/H refs (0 missing; 10 upstream Qt 5/Qt 6 branch pairs only, 0 Anima duplicates) |
| **Shell Syntax (`bash -n`)** | **PASS — 3/3** (`launch-preview.sh`, `upstream-check.sh`, `anima-build-apk.sh`) |
| **Secret & Keystore Hygiene** | **PASS — 0** real `figd_` tokens, `.jks`, or `.keystore` files |

> **Environment Note:** Qt 6 / KDE / Android SDK/NDK is not installed in this container; all checks above are static. Live compilation and GLES3/stylus QA remain tracked in `specs-krita-anima/BACKEND_HANDOFF.md` and `specs-krita-anima/ANDROID_APK_BUILD.md`.


## v3.0.0-alpha.1-ui UI/UX Baseline Freeze (`2026-12-20`, HEAD `8564e56fbe`, tag `v3.0.0-alpha.1-ui`)

Freeze of the Batches 14–17 touch-first QML surface. **Hygiene, verification and tagging only — zero new UI or engine features.**

### Verification Gates (all exit `0`)

| Gate | Command | Result |
| :--- | :--- | :--- |
| **G1 token-sync** | `python krita-anima-figma/scripts/sync-figma-tokens.py --check` | **PASS** — `AnimaTokens.qml` + `qmldir` match `kis-theme-tokens.json` |
| **G2 UI parity** | `python krita-anima-figma/scripts/check-ui-parity.py` | **PASS** — 34 files scanned; unstyled 0 / canonical-hex 0 / unlisted-hex 0 / missing-icon-rows 0 / `<44px` 0 |
| **G3 boundary** | `bash krita-anima-figma/scripts/upstream-check.sh` (Git Bash + `python3→python` shim) | **PASS — 5 / 5** |
| **G4 facade contract** | `python krita-anima-figma/scripts/check-facade-contract.py` | **PASS** — 23 facades consumed; 0 missing mirrors / 0 missing C++ / 0 gating violations |

### Headless Runtime Smoke (`C:\Qt\6.8.0\msvc2022_64\bin\qml.exe -style Basic`, offscreen)

- **Coverage:** `AnimaCanvasShell.qml` + `GalleryScreen.qml` against `MockData.qml` across **4 viewports × 3 uiScale × 3 modes = 36 configs**:
  `390×844`, `600×800`, `1180×820`, `1536×864` × `0.75`, `1.0`, `1.5` × `Illustration`, `Animation`, `Comic`.
- Each config churns `canvasOnly`, the right-edge drawers, the brush/color/actions popovers, sidebar flip, guides, reference and soft-proof toggles; `Comic` opens the Pages + Dialogue drawers and the Perspective preset popover.
- **Result:** `SMOKE_DONE steps=36`, exit `0`, **0** `TypeError` / `ReferenceError` / undefined-binding / binding-loop warnings. Only intentional `qml: [Toast]` notifications emitted.

### Icon-Manifest Dedupe (Figma note `08-5`)

- `frame-delete` → renders the existing **`trash`** icon (`⌫` fallback) in `AnimationTimelineDock.qml`; row dropped.
- `rotate-ccw` → same artwork as **`rotate-cw`**, horizontally mirrored (`mirror: true`); row dropped.
- **Rotate ≠ undo/redo:** `rotate-cw/ccw` (canvas-viewport transform, full-circle `⟳`) kept distinct from `undo`/`redo` (edit-history `↶`/`↷`); no undo/redo artwork aliased.
- Net: **8** authorable Batch-14 SVGs (was 10).

### Baseline Composition (frozen)

- **34** Anima QML components (`ANIMA_QML_NAMES`, identical across G2 + G4); `qmldir` 45 types.
- Shared components extracted from Figma `01_Components`: `DrawerShell` (`20:23`, backs Layers/ComicPages/ComicDialogue drawers), `FloatingSurface` (`20:16`, backs StatusToast + canvas-only Exit pill + phone brush mini-sheet), `ReadingOrderToggle` (`20:18`, Pages full LTR|RTL + Dialogue compact chevron).
- **23** facades consumed; the 3 shared components are purely presentational (zero `*Facade/*Model` properties), so G4 stays at 23.

### Host-Pending (tracked, NOT UI gaps)

- The Kis `*Facade/*Model` `sig*` signals emit but have no `libs/ui/` subscriber yet (save / export / crop / rotate / canvas-info / pressure-curve; layer + comic mutations; perspective; the 9 `KisLegacyDialogBridge` opens).
- **Never compiled:** Batches 15–17 C++ was QML-probed only; the real Qt 6 desktop / Android build is the next milestone (see `ANDROID_APK_BUILD.md`).
- `MockLauncher.qml` still binds pre-Batch-16 facades (comic drawers / perspective verified via headless probe, not the launcher).


## v3.0.1 Batch, Script & Executable Readiness Audit (`2026-12-20`, supersedes tag baseline `a2d21a00cd`)

Hygiene audit of every launcher, shell script and CI draft on disk. **Zero QML, `libs/`, `plugins/` or `packaging/`-manifest feature changes** — script bugs and docs only.

### Script Pass/Fail Table (post-fix state)

| File | Line Endings | Syntax / Dry-Run | Issues Found | Status |
| :--- | :--- | :--- | :--- | :--- |
| `krita-anima-figma/preview/auto-preview.bat` | CRLF 71/71, 0 bare LF | Live: detected `C:\Qt\6.8.0\msvc2022_64\bin\qml.exe`, launched offscreen, `pause`-on-failure correct | **aqt layout gap**: only probed `%QT_VER%\msvc2022_64\bin`; a fresh `aqt install-qt … win64_msvc2022_64 -O C:\Qt` lands in `%QT_VER%\win64_msvc2022_64\bin` → first-run install flow would end "Qt installed but no qml.exe found". Fixed: both layouts probed, `qml.exe` before `qml6.exe`. Quoting (`"%SCRIPT_DIR%"`, trailing-backslash strip), `QT_QUICK_CONTROLS_STYLE=Basic`, delayed-expansion and `endlocal & exit /b %RC%` outside blocks all already correct | **PASS** |
| `krita-anima-figma/preview/launch-preview.bat` | CRLF 61/61, 0 bare LF | Live: resolved Qt 6.8.0, MockLauncher window ran clean (killed by harness) | **Exit-code bug**: `endlocal & exit /b !errorlevel!` sat inside `if defined QML_EXE ( … )` — `endlocal` disables delayed expansion before same-line expansion, so `exit /b` received the literal `!errorlevel!` → launcher **always returned 0** even when qml crashed (empirically confirmed: expected 7, got 0). Fixed: launch/exit moved to top level with `set "RC=%errorlevel%"`; `endlocal & exit /b %RC%` (verified: propagates 7). Also added the aqtinstall `win64_msvc2022_64` fallback dir | **PASS** |
| `krita-anima-figma/preview/launch-preview.sh` | **LF** 37, 0 CR · mode `100755` | `bash -n` OK | **CRLF checkout**: no `*.sh eol=lf` attribute + `core.autocrlf=true` handed bash a CRLF file (breaks `#!/usr/bin/env bash` shebang on Linux/macOS). Fixed via `.gitattributes` + index renormalize. Stale install hint `aqt … 6.7.0 win64_msvc2019_64` corrected to `6.8.0 win64_msvc2022_64 -O C:\Qt` (matches `auto-preview.bat`) | **PASS** |
| `krita-anima-figma/scripts/upstream-check.sh` | **LF** 110, 0 CR · mode `100755` | `bash -n` OK · direct run **5 passed / 0 failed, exit 0** (no shim needed anymore) | **Windows Store-stub bug**: bare `python3` heredoc + `set -euo pipefail` aborted the whole gate at check 1 (exit 49) on stock Windows. Fixed: `PY=(python3|python|py -3)` probed with `-c 'import sys'`. **Dead tally bug**: `if [ $? -eq 0 ]` after a heredoc can never see python's status under `set -e`; rewritten as `if "${PY[@]}" - <<'PY' … PY then … else … fi` | **PASS** |
| `packaging/android/anima-build-apk.sh` | **LF** 124, 0 CR · mode `100755` | `bash -n` OK · `--abi razzle-dazzle` now rejected (rc 1) · valid `--abi arm64-v8a` reaches CMake configure | **No `--abi` validation** (any string silently forwarded to CMake toolchain args). Fixed with explicit `arm64-v8a|x86_64` case guard. Signing is **env-var only** (`KEYSTORE_PATH/KEYSTORE_PASS/KEY_ALIAS/KEY_PASS`, 0 hardcoded passwords, 0 keystore files in repo). `--debug`/`--release`/`--build-dir` flags OK. Doc note: required kit is Qt **6.8+** (CMake `QT_ANDROID_BUILD_ALL_ABI`), usage example says 6.7.3 | **PASS** |
| `.github/workflows/android-apk-draft.yml` | LF (index) | PyYAML parse OK · 6 steps · trigger `workflow_dispatch` only | No push trigger, no plaintext secrets (`env.QT_ANDROID_ROOT != ''` guard keeps template steps inert). Artifact path `build-android-qt6/**/*.apk` matches the build script default. Minor (accepted for a draft): build steps never run until a real Qt 6 Android kit step is added | **PASS** |
| `.github/workflows/windows-exe-draft.yml` | LF (index) | PyYAML parse OK · 3 active steps · `workflow_dispatch` only | Valid, secrets-free, all build steps commented pending Craft/3rdparty cache. Note: commented step references `packaging/windows/krita-anima-setup.iss` which **does not exist yet** (upstream has `packaging/windows/installer/`) — must point at a real `.iss` before enabling | **PASS (draft)** |

### Hygiene Confirms

- **0** real `figd_` tokens tracked anywhere; **0** `.jks` / `.keystore` / `.pk8` files tracked.
- Competitor-app-name scan across `krita-anima-figma/`, `specs-krita-anima/`, `qmlmodules/`, `packaging/android/`, `.github/`: **0** commercial app names. (Single coarse hit was `image/vnd.adobe.photoshop` MIME types in `AndroidManifest.xml` — a file format, not an app name; untouched per the `packaging/` ban.)
- All three `.sh` files keep git mode `100755`.
- `.gitattributes` now pins `*.sh text eol=lf` + `*.py text eol=lf` alongside the existing `*.bat/*.cmd eol=crlf`; index renormalized.

### Post-fix Gates

`G1 sync-figma-tokens --check` **0** · `G2 check-ui-parity` **0** · `G3 upstream-check.sh` **0 (5/5, direct — no shim)** · `G4 check-facade-contract` **0**.

### Shippability Verdict

| Layer | Verdict | Evidence |
| :--- | :--- | :--- |
| **Previewer (Windows)** | **YES** | Both `.bat` launchers live-verified offscreen this audit; 36-config smoke at alpha freeze was error-free |
| **Previewer (Linux/macOS)** | **YES** (conditional: Qt 6 QML tools on PATH) | `launch-preview.sh` now LF + exec bit + correct Qt 6.8 hints; apt/brew guidance present |
| **Compiled binary (Android APK / Windows exe)** | **NO** | Blockers below |

### Remaining Binary Blockers (must close before a shippable build)

1. `packaging/android/apk/AndroidManifest.xml` — no `org.qtproject.qt5.android.*` bindings remain (audit-confirmed); the only Qt 5-era relic is `WRITE_EXTERNAL_STORAGE` (`maxSdkVersion="28"`, line 161) which should be dropped for a scoped-storage Qt 6 manifest, and the file must be regenerated by Qt 6 `androiddeployqt` for a real build.
2. `packaging/android/apk/build.gradle` — still carries the `qt5AndroidDir` property fallback (line ~38; the `qtAndroidDir` Qt 6 path exists but the dual branch needs cleanup to Qt 6-only) and needs an AGP/Gradle bump validated against NDK r27. `MainActivity.java` is clean (0 Qt 5 refs, 0 `renderScript`).
3. **0 live host wiring** — no file in `libs/` or `plugins/` references `kritaqmlcomponents` or any `Kis*Facade`; nothing instantiates `AnimaCanvasShell` inside Krita (`libs/ui` ↔ `qmlmodules/components` gap). All `sig*` signals emit into the void.
4. **Never compiled** — Batch 15–17 C++ facades have only ever been QML-probed; first real CMake/Ninja desktop build will be the next validation gate (`WINDOWS_EASY_BUILD.md`), then `anima-build-apk.sh` (needs a Qt 6.8+ Android kit).
5. `kritaqmlcomponents` has no `GENERATE_EXPORT_HEADER`/export header in its CMake — fine for static Linux/Android links, but a Windows DLL build will need `KRITAQMLCOMPONENTS_EXPORT` hygiene + a checked link order vs `kritaui`/`kritaqmlwidgets` (cycle caveat).
6. `MockLauncher.qml` binds pre-Batch-16 facade set (comic/perspective verified via probe only) — cosmetic for preview, not a build blocker.


## v3.0.2 Batch 18 — Full Krita UI/UX Parity (`2026-12-20`, tag `v3.0.2`)

### Scope Verified
- **Interactive Color Studio (`ColorStudioPopover.qml` + `KisColorStudioFacade`):** Disc tab
  renders a Canvas hue ring (18dp band) with a draggable 22dp thumb and an inset 100dp SV
  square (`SvPicker` inline component, gradient overlay + thumb, full-area drag). Square tab
  swaps to a large SV square + `CapsuleSlider` hue rail (0-360) + live preview chip. All drags
  push through `setColorHsv(h, s, v, alpha)` -> `QColor::fromHsvF`; achromatic foregrounds
  fall back to `m_lastHue`. Alpha survives drags via the `#AARRGGBB` `toString()` parse
  (Qt 6.8 QML `Color` exposes no `alphaF`/`redF` accessors — empirical probe confirmed
  `hsvHue/hsvSaturation/hsvValue` are normalized floats).
- **Adjustments (`AdjustmentsPopover.qml` + `KisAdjustmentsFacade`):** curated list gains
  `halftone` ("Halftone / Screentone"); "More Filters…" `PillButton` toggles an 8-category
  browser (Adjust, Artistic, Blur, Colors, Edge Detection, Enhance, Map, Other; 4 filters
  each) whose delegates call `selectMoreFilter(id, label)` -> `sigMoreFilterRequested`
  (host routes to the legacy Krita filter dialogs via `KisLegacyDialogBridge`).
- **Brush Studio (`BrushLibraryPopover.qml` + `KisBrushLibraryModel`):** per-tab Flow,
  Spacing (0.01-2.0), Stabilization and Grain `CapsuleSlider`s (>=44dp) plus Round/Flat/
  Chalk/Rake tip-shape chips; values stored in `m_studioParams` (`tab/key` -> raw) and read
  back through the new `studioParameter()` Q_INVOKABLE with curated defaults
  (flow 0.9, spacing 0.2, tip Round).
- **Canvas-Only touch entry (`ActionsPopover.qml`):** >=44dp "Canvas Only" PillButton in the
  Canvas tab sets `topBarFacade.canvasOnly = true` and closes the popover; exit remains the
  existing floating pill in `AnimaCanvasShell`.
- **New Canvas format (`GalleryScreen.qml` + `KisGalleryModel`):** Color Space chips (sRGB /
  Display P3 / Adobe RGB / CMYK / Grayscale) and Bit Depth chips (8-bit / 16-bit /
  32-bit float) above the preset list; selection feeds
  `createCanvasFromPreset(id, w, h, dpi, colorSpace, bitDepth)` and
  `sigCreateCanvasRequested`.
- **Metadata sheet (`ActionsPopover.qml` + `KisActionsFacade`):** "Edit Metadata…" toggles
  Title/Author/Notes `TextField`s bound to `docTitle/docAuthor/docNotes` Q_PROPERTYs;
  "Save Metadata" calls `saveDocumentMetadata()` -> `sigDocumentMetadataSaved`.
- **Icon manifest:** dedupe re-confirmed — G2 reports 0 missing rows, 0 duplicate entries.

### Verification Gates (all exit `0`)
- G1 `sync-figma-tokens.py --check` — OK (`AnimaTokens.qml` + `qmldir` match).
- G2 `check-ui-parity.py` — 34 files, 0 errors / 0 warnings (incl. 0 sub-44px hit targets).
- G3 `upstream-check.sh` (Git Bash, direct) — 5/5 pass.
- G4 `check-facade-contract.py` — 23 facades, 0 missing mirrors, 0 C++ gaps, 0 warnings.

### Headless Runtime Smoke (`C:\Qt\6.8.0\msvc2022_64\bin\qml.exe -style Basic`, offscreen)
- 4 viewports x 3 uiScale (0.75/1.0/1.5) x 3 modes = **36 configs**, exit `0`, **zero** unique
  QML errors (TypeError/ReferenceError/binding-loop scan empty).
- Per-config Batch-18 churn: 6 `setColorHsv` pushes across Disc+Square tabs (incl. achromatic
  fallback), halftone select/apply + browser open + `selectMoreFilter`, all five studio params
  set+read on Dynamics + tip default read on Shape, metadata write + `saveDocumentMetadata`,
  CMYK/16-bit and default `createCanvasFromPreset` paths, `canvasOnly` enter+exit.
- Toast log confirms end-to-end routing: "Applied Halftone / Screentone (Filter Layer)",
  "Filter: Halftone (host dialog)", "New Canvas: 2048x2048 @ 300 DPI - CMYK 16-bit",
  "Metadata saved: ...".

### Notes / Host-Pending (not UI gaps)
- C++ facade additions are plain `Q_PROPERTY`/`Q_INVOKABLE` extensions of existing classes —
  no new files, no CMake changes; still compile-unverified until the first real Qt 6 build
  (tracked under the v3.0.1 binary blockers).
- `sigMoreFilterRequested` and the extended `sigCreateCanvasRequested` arity need host-side
  connections when `libs/ui/` wiring lands.

## fix/engine-build-blockers — Phase 3B Engine Build Blockers & Core Facade Wiring (`2026-12-21`)

### Scope Verified (static gates only — no local full-Krita Qt 6 build)
- **Blocker 1 (export cycle):** `libs/ui/AnimaHostController.{h,cpp}` created — header-free,
  meta-only host bridge (`QObject*` + `QMetaObject::invokeMethod("attachView", ...)`,
  `KRITAUI_EXPORT`). No `kritaqmlcomponents_export.h` exists anywhere (`find` = 0), no
  `kritaqmlcomponents` reference in `libs/ui/CMakeLists.txt`, and `kritaqmlcomponents ->
  kritaui` stays the only link edge. Facades self-register from their constructors
  (`AnimaHostController::registerFacade(this)`) with a pending-queue drained when the first
  host appears; `attachView` implementations `qobject_cast` to `KisView` on the components side.
- **Blocker 2 (backend wiring):** `KisThumbSidebarFacade`, `KisTopBarFacade`,
  `KisLayersDrawerModel`, `KisBrushLibraryModel`, `KisColorStudioFacade`, `KisActionsFacade`
  gained `Q_INVOKABLE void attachView(QObject *)` with live `KisView` bindings (undo stack,
  resource provider FG/BG + opacity, `KisNodeModel` via LayerBox's `setDummiesFacade` recipe,
  `KisResourceModel(PaintOpPresets)`, `KoToolManager`, view actions through the TouchDocker
  `KisActionManager`-first lookup). `AnimaFeatureFlags::setEnableAnimaShell` now pushes the
  runtime flag into the host bridge.
- **Blocker 3 (Gradle):** removed the `qt5AndroidDir` fallback from
  `packaging/android/apk/build.gradle`; `AndroidManifest.xml:161` `maxSdkVersion="28"` kept.
- **Blocker 4 (Android JNI guards):** audit proved the tree is **already migrated** — all 23
  live `QAndroidJniObject`/`org.qtproject.qt5` occurrences sit in provably Qt 5-only `#else`
  regions (0 violations); zero edits required.

### Verification Gates (all exit `0`)
- G1 `sync-figma-tokens.py --check` — OK (this batch touches no tokens).
- G2 `check-ui-parity.py` — 34 files, 0 errors / 0 warnings (no QML visual changes).
- G3 `upstream-check.sh` (Git Bash, direct) — 5/5 pass (new C++ stays Qt 6-gated;
  `AnimaHostController.cpp` compiles under Qt 5 too and names no Widgets).
- G4 `check-facade-contract.py` — 23 facades, 0/0/0/0 (`attachView` is C++-only, no new
  facade names, no QML contract drift).
- `rg qt5AndroidDir packaging/android/` — **0** matches.
- Guard verifier (`p3b_verify.py`, Python) — `total live occurrences: 23 / in provably
  Qt5-only regions: 23 / violations: 0`, exit `0`.
- Headless `qml.exe -style Basic` (offscreen) mock launcher — boots with zero QML errors.

### Notes / Known Limitations (documented, not bugs)
- All Phase 3B C++ is **compile-unverified** until the first real Qt 6 full-Krita build.
- Brush **size/flow external sync is unwireable**: `KisCanvasResourceProvider` exposes
  `size()/setSize` and `opacity()` but no `sigSizeChanged`/`sigFlowChanged` signals;
  ThumbSidebar size/flow stay facade-local.
- **No vertical view mirror** in Krita (`mirror_canvas` is horizontal-only) →
  `flipVertical()` stays signal-only.
- Layers drawer **thumbnails** and brush **stroke previews** remain mock-backed until an
  async `QImageProvider` lands (next phase).
