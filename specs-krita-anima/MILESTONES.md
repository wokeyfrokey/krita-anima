# `krita-anima` Milestones & Refactoring Roadmap

> **Single Source of Truth:** This document defines the phased modernization roadmap for `krita-anima`. All future engineering sessions must consult this file together with [`UI_SPEC.md`](UI_SPEC.md) and [`TESTING.md`](TESTING.md) before modifying code.

---

## Always-Check Rules

1. **Read First:** Before starting any task, read `specs-krita-anima/MILESTONES.md`, `specs-krita-anima/UI_SPEC.md`, and `specs-krita-anima/TESTING.md`.
2. **Update Status:** Update the **Status Tracker Table** below whenever a phase or milestone moves to `In Progress`, `Blocked`, or `Complete`.
3. **No Qt 5 Regressions:** Do not introduce new `org.qtproject.qt5.android.*` bindings, Qt 5-only APIs, or new `Q_OS_ANDROID` conditionals inside desktop dialogs or `KisMainWindow`.
4. **License Compliance:** Keep all new and modified files **GPLv3-or-later** (`SPDX-License-Identifier: GPL-3.0-or-later`) or compatible with upstream KDE Krita licensing where modifying existing LGPL files.
5. **Repo Grounding:** Keep every architectural decision tied to verified targets in this repository (`libs/`, `plugins/`, `qmlmodules/`, `packaging/android/apk/`).

---

## Repository Baseline Summary

| Metric / Component | Current State |
| :--- | :--- |
| **Version (`CMakeLists.txt`)** | Dual state: `5.4.0-prealpha` (Qt 5 default) / `6.1.0-prealpha` (`QT_MAJOR_VERSION=6`) |
| **Core Libraries (`libs/`)** | 23 subdirectories (~3,950 C++/H files); `libs/ui/` is the largest monolith (1,119 C++/H files, 94 `.ui` files) |
| **Plugins (`plugins/`)** | 14 categories (~2,340 files), including `paintops` (581), `dockers` (444), `tools` (263) |
| **QML Foundation (`qmlmodules/`)** | `org.krita.components` (~30 QML controls, `KisTheme`, `KisNumParser`, `KisCubicCurveQMLWrapper`, `KisQmlPopupWidgetManager`) and `kritaqmlwidgets` (`KisQQuickWidget`, `KisQQuickPopupWidget`) |
| **Existing QML Pilots** | `plugins/dockers/textproperties` (44 `.qml` files) and `plugins/tools/svgtexttool` (4 `.qml` files) |
| **Reactive State (`lager::`)** | Used in 237 files (concentrated in `plugins/paintops/libpaintop` [94], `libs/flake/text` [20], paintop plugins, and `libs/ui/dialogs` [7]) |
| **Legacy UI Surface** | 279 `.ui` Designer files total vs. 83 `.qml` files |
| **Android Shell** | 13 `.java` files, 0 `.kt` files, 4 XML layouts (`donation_dialog_layout.xml`, `donation_item_layout.xml`, `scaling_dialog_layout.xml`, `divider_layout.xml`) |
| **Android SDK / NDK (`build.gradle`)** | `targetSdkVersion 36`, `minSdkVersion 24`, `buildToolsVersion "36.0.0"`, `ndkVersion "27.3.13750724"`, AGP `8.12.0` (`README.android.md` is stale: NDK `r18b`, API 21/28, Java 8) |

---

## Status Tracker Table

| Milestone | Owner | Status | Key Files | Exit Criteria |
| :--- | :--- | :--- | :--- | :--- |
| **Phase 0: Baseline & Specs** | Maintainers / Agents | **Complete (2026-12-19)** | `specs-krita-anima/MILESTONES.md`, `specs-krita-anima/UI_SPEC.md`, `specs-krita-anima/TESTING.md` | All three spec files committed, baseline snapshot recorded, and `pre-refactor-baseline` tag pushed to `origin/master`. |
| **Phase 1: Android Qt 6 Migration & Cleanup** | Agents (`phase-1/android-qt6-migration`) | **In Progress (Static Complete — Pending Qt 6 SDK Build)** | `CMakeLists.txt`, `packaging/android/apk/{AndroidManifest.xml,build.gradle,proguard-rules.pro}`, `packaging/android/apk/src/org/krita/android/{MainActivity,ConfigsManager,DonationHelper}.java`, `libs/ui/KisAndroidScaling.cpp`, `libs/global/KisAndroidPlatformInterface.h`, `README.android.md` | Zero `org.qtproject.qt5.android.*` in `packaging/android/` (**done**); `QT_MAJOR_VERSION=6` default on Android (**done**); `renderScript true` removed (**done**); `WRITE_EXTERNAL_STORAGE` scoped to API 28 (**done**); `densityAdjustment` gated off on Qt 6 (**done**); `README.android.md` synced (**done**). **Follow-up:** update remaining C++ JNI `org/qtproject/qt5/android/QtNative` calls in `KisAndroidUtils.cpp`, `KisAndroidExitInfo.cpp`, `KisMainWindow.cpp`, `KisAndroidMediaEncoderRunnable.cpp`, and run full Qt 6 Android SDK/NDK build. |
| **Phase 2: MVP Vertical Slice (3 Components)** | Agents (`phase-2/mvp-vertical-slice`) | **In Progress (Ready for Go/No-Go Testing)** | `qmlmodules/components/KisGalleryModel.*`, `qmlmodules/components/KisThumbSidebarFacade.*`, `qmlmodules/components/KisLayersDrawerModel.*`, `qmlmodules/components/qml/{GalleryScreen,ThumbSidebar,LayersDrawer}.qml`, `qmlmodules/components/CMakeLists.txt` | All 3 MVP components implemented on Qt 6 `org.krita.components` without modifying `KisMainWindow` or `KisOpenGLCanvasRenderer`. **Next:** run Android device Go/No-Go GLES3 frame-pacing and `QQuickWidget` input-routing tests. |
| **Phase 3: Engine Decoupling** | Agents (`phase-3/decouple-kritaflake`) | **Static Cleanup Complete (`2026-12-19`, pending compiler-verified follow-ups)** | `libs/resources/CMakeLists.txt` (**done**), `libs/command/CMakeLists.txt` (**done**), `libs/image/CMakeLists.txt` (`kritawidgets`, `QApplication`, 11 `KoIcon.h` removed), `libs/flake/CMakeLists.txt` (`OpenGLWidgets` + 8 `QApplication` removed) | Safe non-breaking static pass done across all 4 libs. **Compiler-verified follow-ups:** `kritaimage` (`KisIconUtils::loadIcon` + `KisConfigWidget` [217 refs] / `KisPaintOpConfigWidget` [16 refs]); `kritaflake` (`KisKActionCollection` [8 files], `KPageDialog` [1 file], `KisIconUtils` [3 files], `KoShapeConfigWidgetBase` [22 files]). |
| **Phase 4: Full Touch-First QML UI** | Agents (`phase-4/touch-first-qml-ui`) | **Implemented (`2026-12-19`, pending Qt 6 runtime QA)** | `qmlmodules/components/{KisBrushLibraryModel,KisColorStudioFacade,KisRadialMenuFacade,KisEyedropperLoupeFacade}.{h,cpp}`, `qmlmodules/components/qml/{BrushLibraryPopover,ColorStudioPopover,RadialQuickMenu,EyedropperLoupe}.qml`, `qmlmodules/components/CMakeLists.txt` | All 4 popovers/overlays implemented strictly inside Qt 6 `org.krita.components` CMake block. Legacy `KisPopupPalette` and `KisVisualColorSelector` preserved as fallbacks. **Next:** Qt 6 runtime QA & C++ host wiring. |
| **v1.0.0 Core UI Complete** | Agents (`feat/v1-core-ui-complete`) | **Implemented (`2026-12-19`, pending Qt 6 runtime QA)** | `TopBar`, `ActionsPopover`, `AdjustmentsPopover`, `SelectionBar`, `TransformBar`, enhanced `LayersDrawer` (+ Smart Layer menu, swipe actions, Alpha Lock, Blend Mode picker), `ColorDropOverlay`, `StatusToast`, `PhoneBottomBar`, `AnimaCanvasShell` | All 10 core v1.0.0 touch-first QML components implemented inside Qt 6 blocks; **v2.0.0 explicitly deferred** (3-mode switcher, animation filmstrip, comic panel tools, cloud sync, brush engine rewrites). |
| **v1.5.0: Krita Parity Bridge & v2.0.0 Foundation** | Agents (`feat/v1.5-parity-and-v2-prep`) | **Complete (Static — tag `v1.5.0-prep`, `2026-12-19`)** | `KisLegacyDialogBridge.{h,cpp}`, `KisToolOptionsFacade.{h,cpp}`, `ToolOptionsPopover.qml`, `KisStudioModeFacade.{h,cpp}`, `AnimaBrushKeys.h`, `CloudSyncProvider.h`, `ActionsPopover.qml`, `GalleryScreen.qml`, `AnimaCanvasShell.qml` | All 9 desktop Krita dialogs bridged from `ActionsPopover`; dynamic `ToolOptionsPopover` added; `StudioMode`, `anima/*` brush keys, and abstract `CloudSyncProvider` hooks staged behind feature flags with zero v2.0.0 UI/SDK bloat. |
| **v1.7.0: Zero-Compile Desktop Preview & Pre-Flight Config** | Agents (`feat/v1.7-desktop-mock-preview`) | **Complete (Static — tag `v1.7.0-preview`, `2026-12-19`)** | `krita-anima-figma/preview/{qmldir,MockData.qml,MockLauncher.qml,README.md}` | Zero-compile `qml6` previewer covers Phone/Tablet/Desktop viewports, Gallery, Canvas Shell, popovers, contextual bars, loupe, quick menu, and toast; CMake Qt 6 block & Figma MCP config verified clean. |
| **v1.7.5: Upstream Krita Sync Preparation** | Agents (`chore/v1.7.5-upstream-sync-prep`) | **Complete (Static — tag `v1.7.5-sync-ready`, `2026-12-19`)** | `specs-krita-anima/UPSTREAM_SYNC.md`, `krita-anima-figma/scripts/upstream-check.sh`, `qmlmodules/components/AnimaFeatureFlags.h`, `qmlmodules/components/CMakeLists.txt` | Fork boundary and merge runbook documented; read-only `upstream-check.sh` passed 5/5 checks; feature flags centralized in `AnimaFeatureFlags.h`. |
| **v2.0.0 Track A: 3-Mode Studio** | Agents (`feat/v2.0-three-mode-studio`) | **Implemented (`2026-12-19`, tag `v2.0.0-alpha.1`)** | `AnimaFeatureFlags.h`, `KisStudioModeFacade.h`, `TopBar.qml`, `ThumbSidebar.qml`, `AnimaCanvasShell.qml`, `KisAnimationTimelineFacade.{h,cpp}`, `AnimationTimelineDock.qml`, `KisComicModeFacade.{h,cpp}`, `ComicModePill.qml`, `MockData.qml`, `MockLauncher.qml` | `Illustration \| Animation \| Comic` mode switcher pill enabled by default; collapsible filmstrip timeline + Onion Skin popover; Comic contextual pill; `ThumbSidebar` animation transport swap; `upstream-check.sh` 5/5 pass. |
| **v3.0.0-alpha.1-ui: UI/UX Baseline Freeze** | Agents (`chore/v3-lock-ui-baseline`) | **Complete (`2026-12-20`, tag `v3.0.0-alpha.1-ui` @ `8564e56fbe`)** | `qmlmodules/components/qml/{DrawerShell,FloatingSurface,ReadingOrderToggle}.qml`, `krita-anima-figma/mappings/icon-manifest.md`, `specs-krita-anima/{MILESTONES,TESTING}.md` | Batches 14–17 UI/UX frozen: 34 Anima QML components, 3 shared components extracted (`DrawerShell`/`FloatingSurface`/`ReadingOrderToggle`, Figma `01_Components` 20:16/20:18/20:23), icon-manifest deduped (8 authorable Batch-14 SVGs; `frame-delete`→`trash`, `rotate-ccw`→mirrored `rotate-cw`, rotate ≠ undo/redo documented). Gates **G1–G4 all exit 0**; headless Qt 6.8 `qml.exe` smoke **36/36 configs (4 viewports × 3 uiScale × 3 modes), 0 errors, 0 warnings**. No new UI/engine features; hygiene + verification + tag only. |
| **v3.0.1 Script & Executable Readiness Audit** | Agents (`chore/v3.0.1-script-audit`) | **Complete (`2026-12-20`)** | `krita-anima-figma/preview/{auto-preview,launch-preview}.bat`, `krita-anima-figma/preview/launch-preview.sh`, `krita-anima-figma/scripts/upstream-check.sh`, `packaging/android/anima-build-apk.sh`, `.gitattributes`, `specs-krita-anima/{MILESTONES,TESTING}.md` | Audited all launchers/build scripts/CI drafts: **5 real bugs fixed** — `launch-preview.bat` broken `endlocal & exit /b !errorlevel!` inside a block (always reported 0), `upstream-check.sh` bare `python3` Store-stub abort + dead `$?` tally under `set -e`, `.sh` files checked out CRLF (no `*.sh eol=lf` rule; breaks shebang on Linux/macOS), `auto-preview.bat` + `launch-preview.bat` missed the aqtinstall layout `C:\Qt\<ver>\win64_msvc2022_64\bin`, `anima-build-apk.sh` accepted any `--abi` value. Both `.bat` launchers live-verified offscreen; G1–G4 all exit 0. **Preview shippable: YES** (Windows + Linux/macOS hosts with Qt 6). **Compiled binary shippable: NO** (Qt 5-era `packaging/android/apk` Gradle/Manifest relics + 0 `libs/ui/` host wiring — see `TESTING.md`). |
| **v3.0.2 Batch 18: Full Krita UI/UX Parity** | Agents (`main`) | **Complete (`2026-12-20`, tag `v3.0.2`)** | `ColorStudioPopover.qml`, `AdjustmentsPopover.qml`, `BrushLibraryPopover.qml`, `ActionsPopover.qml`, `GalleryScreen.qml`, `KisColorStudioFacade.*`, `KisAdjustmentsFacade.*`, `KisBrushLibraryModel.*`, `KisGalleryModel.*`, `KisActionsFacade.*`, `MockData.qml` | Interactive HSV color disc (draggable hue ring + SV square) and Classic Square picker (SV square + hue slider) writing live through `setColorHsv()`; Halftone/Screentone adjustment + full 8-category "More Filters…" browser routing `sigMoreFilterRequested` to host legacy dialogs; brush Studio Flow/Spacing/Stabilization/Grain sliders + Round/Flat/Chalk/Rake tip-shape chips persisted via `setStudioParameter`/`studioParameter`; >=44dp "Canvas Only" touch entry in the Actions Canvas tab; New-Canvas Color Space (sRGB/Display P3/Adobe RGB/CMYK/Grayscale) + Bit Depth (8/16/32f) chips feeding `createCanvasFromPreset`; editable Title/Author/Notes metadata sheet with `saveDocumentMetadata()`. Icon-manifest dedupe re-confirmed (0 rows missing). G1-G4 exit 0; 36-config offscreen smoke with zero QML errors. |
| **Phase 5: Adaptive Breakpoints & Advanced Features (v2.0.0 Track B+)** | Unassigned | **Planned / Deferred** | `packaging/android/apk/AndroidManifest.xml`, `libs/ui/KisAndroidFileProxy.h`, `libs/ui/tool/kis_tool_freehand*`, `packaging/android/apk/src/org/krita/android/` | Live cloud sync backend (`CloudSyncProvider`), Kotlin SAF zero-copy URI handling replacing `KisAndroidFileProxy` cloning, draw-and-hold shape snapping, real Android GLES3 QA. |

---

## Detailed Phased Roadmap

### Phase 0 — Baseline & Docs
- Establish `/specs-krita-anima` (`MILESTONES.md`, `UI_SPEC.md`, `TESTING.md`) as the single source of truth.
- Verify repository baseline (file counts, CMake dependencies, Android manifest/Gradle config, existing QML/Lager footprint).

### Phase 1 — Android Qt 6 Migration & Cleanup
- **Qt 6 Default:** Switch `QT_MAJOR_VERSION` default to `6` in `CMakeLists.txt` for Android builds.
- **Android Bindings Migration:**
  - Migrate `packaging/android/apk/AndroidManifest.xml` off `org.qtproject.qt5.android.bindings.QtApplication` and `org.qtproject.qt5.android.bindings.QtActivity`.
  - Migrate `packaging/android/apk/src/org/krita/android/MainActivity.java` off `org.qtproject.qt5.android.QtNative` and reflection on `org.qtproject.qt5.android.QtSurface.setHideTouchAndStylusCursors`.
  - Update `packaging/android/apk/build.gradle` to remove Qt 5.15 `qt5AndroidDir` assumptions.
- **Deprecated Android Cleanup:**
  - Remove `buildFeatures { renderScript true }` in `packaging/android/apk/build.gradle`.
  - Audit and scope/remove `android.permission.WRITE_EXTERNAL_STORAGE` in `packaging/android/apk/AndroidManifest.xml`.
  - Replace the patched `QPlatformScreen::densityAdjustment` private-header hack in `libs/ui/KisAndroidScaling.cpp` (244 lines) with standard Qt 6 DPR scaling.
- **Platform Abstraction:** Consolidate scattered `KisAndroid*` files (`libs/global/KisAndroidCrashHandler.*`, `KisAndroidExitInfo.*`, `KisAndroidLogHandler.*`, `KisAndroidUtils.*`; `libs/ui/KisAndroidDonations.*`, `KisAndroidFileProxy.*`, `KisAndroidScaling.*`, `animation/KisAndroidMediaEncoderRunnable.*`; `plugins/extensions/buginfo/DlgAndroidLogcatDumper.*`) behind a single platform interface to curb `Q_OS_ANDROID` scatter (`KisDlgAnimationRenderer.cpp`: 32, `KisMainWindow.cpp`: 20, `KisApplication.cpp`: 15).
- **Documentation Sync:** Rewrite `README.android.md` to match actual Gradle/NDK/SDK versions (`targetSdkVersion 36`, `minSdkVersion 24`, `ndkVersion "27.3.13750724"`, AGP `8.12.0`).

### Phase 2 — MVP Vertical Slice (3 Components)
Build the smallest end-to-end slice validating `org.krita.components` + `KisQQuickWidget` on Android without rewriting `KisMainWindow` (3,478 lines):

1. **QML Gallery / Welcome Screen**
   - Replace `KisWelcomePageWidget` (`libs/ui/KisWelcomePageWidget.h`, `ui_KisWelcomePage.h`) with a `KisQQuickWidget` host backed by a `QAbstractListModel` for recent documents and new-canvas presets.
   - Zero OpenGL canvas compositing risk; validates touch scrolling, `KisTheme`, and responsive grid layout.
2. **Floating Edge Thumb Sidebar**
   - Thin translucent QML overlay above `KisOpenGLCanvas2` (`libs/ui/opengl/kis_opengl_canvas2.h`).
   - Controls: vertical Brush Size slider, quick Eyedropper button, vertical Opacity slider, Undo/Redo buttons.
   - Bound to `KisCanvasResourceProvider` and undo/redo actions (`KisTouchGestureAction` hooks).
3. **Auto-Dismissing QML Layers Drawer**
   - Backed directly by `KisNodeModel` (`libs/ui/kis_node_model.h`, `libs/ui/kis_node_model.cpp`), decoupling from `plugins/dockers/layerdocker/` desktop widgets (20 files, 1 `.ui`).
   - Features: visibility toggle, active layer selection, drag-to-reorder, inline opacity slider, and async layer thumbnails.

> **Go/No-Go Gate (End of Phase 2):**
> Measure Android GLES3 frame pacing, touch-to-ink latency, memory footprint, and input routing with `QQuickWidget` stacked over `KisOpenGLCanvas2` (`public QOpenGLWidget` inside `QMdiArea`).
> **If compositing stalls, drops frames, flickers, or steals stylus/touch events:** pause Phase 4 UI work and move `KisOpenGLCanvasRenderer` (`libs/ui/opengl/KisOpenGLCanvasRenderer.h`) into a Qt 6 Qt Quick scene/underlay (`QQuickFramebufferObject` or `QQuickWindow::beforeRendering`) before proceeding.

### Phase 3 — Engine Decoupling
Remove `PUBLIC` widget dependencies from core engine libraries so headless or pure Qt Quick shells no longer pull in `QtWidgets`:

- `libs/command/CMakeLists.txt`: remove `PUBLIC` link to `Qt::Widgets` (and audit `kritawidgetutils`).
- `libs/resources/CMakeLists.txt`: remove `PUBLIC` link to `Qt::Widgets`.
- `libs/flake/CMakeLists.txt`: remove `PUBLIC` link to `kritawidgetutils` and `KF::WidgetsAddons` (and review `PRIVATE` `Qt::OpenGLWidgets`).
- `libs/image/CMakeLists.txt`: remove `PUBLIC` links to `kritawidgets` and `kritawidgetutils` (also unblocks `libs/brush/CMakeLists.txt`, which inherits them transitively via `kritaimage`).

### Phase 4 — Full Touch-First QML UI
- **Brush Library & Studio Popover:** Category filter + stroke-preview cards + compact property sliders, reusing existing `lager::` models (`plugins/paintops/libpaintop`, 94 files) and `org.krita.components`.
- **Color Studio Popover:** Display color-managed disc/square/harmony/palettes (preserving `kis_display_color_converter` ICC/display profiles) plus a detachable mini-palette. Replaces desktop widgets in `plugins/dockers/advancedcolorselector/` (60 files) and `plugins/dockers/smallcolorselector/` (17 files).
- **QML Radial Quick Menu:** Rebuild `KisPopupPalette` (`libs/ui/kis_popup_palette.h`, 1,603 lines in `.cpp`) in QML with customizable action slots, decoupling `KisFavoriteResourceManager` and `KoColorDisplayRendererInterface`.
- **Long-Press Finger Eyedropper Loupe:** Pair `KisTouchHoldEventsPostponer` (`libs/ui/input/KisTouchHoldEventsPostponer.h`) and `KisAsyncColorSamplerHelper` (`libs/ui/tool/KisAsyncColorSamplerHelper.h`) / `kis_color_sampler_stroke_strategy.*` with an offset magnified QML loupe overlay above the finger.

### Phase 5 — Adaptive Breakpoints & Advanced Features
- **Responsive Design Tokens:** Add breakpoint tokens (compact phone vs. expanded tablet) and touch-target metrics (`44–48dp`) to `KisTheme` (`qmlmodules/components/KisTheme.h`).
- **Phone Form-Factor Support:** Relax `<supports-screens>` in `packaging/android/apk/AndroidManifest.xml` (lines 149–153 currently set `normalScreens="false"` and `smallScreens="false"`).
- **Incremental Kotlin Shell & Zero-Copy Storage:** Convert Android OS integration files in `packaging/android/apk/src/org/krita/android/` incrementally to Kotlin; implement SAF/zero-copy file descriptor passing to replace `KisAndroidFileProxy` (`libs/ui/KisAndroidFileProxy.h`) cloning `content://` URIs to internal storage.
- **Draw-and-Hold Geometric Shape Snapping (Greenfield):** Implement stroke-end hold detection, line/arc/ellipse/polyline fitting, live preview swap, and undo-safe stroke commit in `libs/ui/tool/kis_tool_freehand*` (no existing implementation in `libs/ui/` or `plugins/tools/basictools/`).

### v2.0.0 Track A — 3-Mode Studio (`v2.0.0-alpha.3`)
- **Status:** Complete (static QA) — branch `feat/v2.0-three-mode-studio`, tag `v2.0.0-alpha.3`.
- **Includes:** `Illustration | Animation | Comic` mode switcher pill & morphing `TopBar` / `PhoneBottomBar` / `ThumbSidebar`, `AnimationTimelineDock`, `ComicModePill`, persistent `UI Scale` (`75%–150%`), dynamic `topChromeClearance` & `contextualBottomMargin` across all breakpoints, and 1:1 `MockData.qml` parity stubs.

### v2.0.0 Beta 1 — First-Run Setup Wizard (`v2.0.0-beta.1-setup`)
- **Status:** Complete (static QA) — branch `feat/v2.0-setup-wizard`, tag `v2.0.0-beta.1-setup`.
- **Includes:** `KisSetupWizardFacade.{h,cpp}` (`QSettings` key `"anima/setupCompleted"`), 4-step `SetupWizard.qml` (Welcome, Default Studio Mode, Handedness & live UI Scale, Input/Gestures & optional `/krita-anima` Cloud Sync notice), `Re-run Setup Wizard` row in `ActionsPopover.qml`, and live `MockLauncher.qml` integration.

### v2.0.0 RC 1 — Android APK Build Setup (`v2.0.0-rc.1-apk-ready`)
- **Status:** Build pipeline ready (pending Qt 6 Android SDK/NDK runner) — branch `chore/v2.0-apk-build-setup`, tag `v2.0.0-rc.1-apk-ready`.
- **Includes:** `packaging/android/anima-build-apk.sh` (`--debug`/`--release`, env-var signing only), `specs-krita-anima/ANDROID_APK_BUILD.md`, and manual-only `.github/workflows/android-apk-draft.yml`.

## v2.1.0 — Desktop Capabilities Parity (`v2.1.0-desktop-parity`)
- **Status:** Complete (static QA) — branch `feat/v2.1-desktop-capabilities`, tag `v2.1.0-desktop-parity`.
- **Includes:** `isDesktopWide` (`width >= 1280`) + persistent `pinDesktopPanels` (`QSettings` `"anima/pinDesktopPanels"`), `DesktopShortcuts.qml` (`Ctrl+Z`/`Ctrl+Shift+Z`/`Ctrl+Y`, `B`/`S`/`E`/`V`/`Ctrl+T`, `[`/`]`, `Tab`, `1`/`2`/`3`, `Space`), hover highlights & `ToolTip` hints across `TopBar`, `ThumbSidebar`, `AnimationTimelineDock`, and `ComicModePill`, and `Pin Panels` toggle in `ActionsPopover` & `MockLauncher`.

## v2.5.0 — Final UI Sign-Off & Backend Handoff (`v2.5.0-handoff-ready`)
- **Status:** UI & architecture signed off (static QA) — branch `chore/v2.5-backend-handoff`, tag `v2.5.0-handoff-ready`.
- **Includes:** Final automated sweep recorded in `specs-krita-anima/TESTING.md` and complete 18-facade C++ integration contract in `specs-krita-anima/BACKEND_HANDOFF.md` (covering live `KisOpenGLCanvas2` mounting, Track B `AnimaBrushKeys.h`, Track C `CloudSyncProvider.h`, and future parity backlog).

## v2.9.9.5 — Easy Windows Preview & Cloud Build Prep
- **Status:** Complete (static QA) — branch `chore/v2.9.9.5-easy-build-preview`, tag `v2.9.9.5`.
- **Includes:** `krita-anima-figma/preview/launch-preview.bat` (double-click zero-compile QML preview with auto `qml6.exe` discovery and aqtinstall fallback instructions), manual-only `.github/workflows/windows-exe-draft.yml` (cloud `krita.exe` build template: KDE Craft + `-DQT_MAJOR_VERSION=6 -DBUILD_TESTING=OFF` + `windeployqt` + Inno Setup steps pre-written and commented until the 3rdparty cache is attached), and `specs-krita-anima/WINDOWS_EASY_BUILD.md` (Option A preview / Option B `x64` & `arm64` `.exe` guide with the Qt 6 CMakeLists gating pre-compile note).
- **Follow-ups:** `launch-preview.bat` exit-code fix — delayed `!errorlevel!` expansion (`0cf66f779f`); new `krita-anima-figma/preview/auto-preview.bat` self-installing launcher (`aqtinstall` + Qt 6.8.0 → `C:\Qt`, then launch) (`73c7697d37`); parse-safe flat rewrite of `auto-preview.bat` (`81b3680f4a`); live Qt 6.8.0 runtime validation — Qt 6 ships the viewer as `qml.exe` (not `qml6.exe`), the `AnimaPreview` module `qmldir` moved into its own folder so `import AnimaPreview` resolves via `-I`, and launchers now pass `-style Basic` (native Vista style ignores control customization). Preview confirmed booting with zero QML errors.

## Phase 3B — Engine Build Blockers & Core Facade Backend Wiring (`fix/engine-build-blockers`)
- **Status:** Code complete (static QA; compile-unverified until the first real Qt 6 full-Krita build) — branch `fix/engine-build-blockers`, commit `fd34c307c0`, pushed to `origin`.
- **Includes:** Header-free meta-only `AnimaHostController` in `libs/ui` (Option A — no `kritaui -> kritaqmlcomponents` link edge, no export header, `QMetaObject::invokeMethod("attachView")` bridging; Qt 6-gated `KisMainWindow` instantiation + runtime gate pushed from `AnimaFeatureFlags::setEnableAnimaShell`); `attachView(QObject*)` backend wiring for `KisThumbSidebarFacade` (undo stack, opacity, eyedropper tool), `KisTopBarFacade` (FG color, tool mirror, canvas-only), `KisColorStudioFacade` (FG/BG write-through), `KisLayersDrawerModel` (owned `KisNodeModel` via the LayerBox `setDummiesFacade` recipe), `KisBrushLibraryModel` (`KisResourceModel(PaintOpPresets)` ↔ provider preset), `KisActionsFacade` (TouchDocker action-lookup recipe: save / mirror / canvas rotate); `packaging/android/apk/build.gradle` `qt5AndroidDir` fallback removed; Qt 6 Android JNI guard audit (23/23 occurrences provably Qt 5-only, 0 violations).
- **Known limitations (documented in `BACKEND_HANDOFF.md`):** brush size/flow external sync unwireable (no `sigSizeChanged`/`sigFlowChanged` on `KisCanvasResourceProvider`); no vertical view mirror in Krita (`flipVertical()` stays signal-only); layers/brush thumbnails remain mock-backed pending an async `QImageProvider`.
- **Verification:** Gates G1–G4 (`check-all.cmd`) exit `0`; `rg qt5AndroidDir packaging/android/` = 0 matches; guard verifier exit `0`; offscreen `qml.exe` mock launcher boots clean.
