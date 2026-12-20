# Krita Anima — Engineering Handover (`fix/engine-build-blockers` → `v1.0.0.0.0`)

## 1. Project Summary
**`krita-anima`** is a touch-first, mobile + desktop Qt 6 / QML UI shell layered over Krita's existing C++ engine (`libs/ui`, `libs/image`, `libs/flake`, `libs/resources`, `libs/command`) without a dual-language Kotlin/Compose rewrite[cite: 2]. Upstream Krita sync is protected by keeping Anima QML and `QML_ELEMENT` facades gated inside `if (QT_MAJOR_VERSION STREQUAL "6")` in `qmlmodules/components/CMakeLists.txt`[cite: 2, 4].

## 2. What Happened (Complete Chronology)
1. **Foundation & Roadmaps (`v1.0.0` → `v1.7.5-sync-ready`):**
   - Built the dark frosted-glass QML shell (`TopBar`, `ThumbSidebar`, `PhoneBottomBar`, `LayersDrawer`, `BrushLibraryPopover`, `ColorStudioPopover`, `RadialQuickMenu`, `EyedropperLoupe`, `ActionsPopover`, `AdjustmentsPopover`, `ToolOptionsPopover`, `GalleryScreen`)[cite: 2].
   - Added `KisLegacyDialogBridge` (9 desktop dialog escape hatches), `AnimaBrushKeys.h` (`anima/*` XML namespace), abstract `CloudSyncProvider.h`, `AnimaFeatureFlags.h`, `UPSTREAM_SYNC.md`, and `upstream-check.sh`[cite: 2].
   - Added zero-compile `qml6` previewer (`MockLauncher.qml`, `MockData.qml`, `launch-preview.sh`, `launch-preview.bat`, `auto-preview.bat`)[cite: 2, 6].
2. **3-Mode Studio & Onboarding (`v2.0.0-alpha.1` → `v2.0.0-rc.1-apk-ready`):**
   - Added `StudioMode` (`Illustration | Animation | Comic`), `AnimationTimelineDock`, `ComicModePill`, 75–150% `uiScale`, phone top micro-bar, and `SetupWizard.qml`[cite: 2].
   - Created `packaging/android/anima-build-apk.sh`, `specs-krita-anima/ANDROID_APK_BUILD.md`, and manual-only `.github/workflows/android-apk-draft.yml` + `windows-exe-draft.yml`[cite: 2, 4].
3. **Figma Parity & Batches 1–18 (`v2.9.9.5` → `v3.0.2`):**
   - Implemented the `AnimaGlass` primitive kit (`GlassSurface`, `PillButton`, `CapsuleSlider`, `IosSwitch`, `PopoverCard`, `AnimaIcon`) and bound all hex literals to `AnimaTokens.*`[cite: 8].
   - Consolidated reusable shells (`DrawerShell.qml`, `ReadingOrderToggle.qml`, `FloatingSurface.qml`), fixed phone/tablet traps, and passed all 4 static gates (`G1`–`G4`) plus a 36-config Qt 6.8 `qml.exe` offscreen smoke matrix[cite: 4].
4. **Pre-Compile Reality Audit & Engine Blocker Fixes (`fix/engine-build-blockers` @ `be039f9d2e`):**
   - **Export cycle resolved:** Added meta-only `libs/ui/AnimaHostController.{h,cpp}` (zero `kritaqmlcomponents` references in `libs/ui/CMakeLists.txt`). Uses `QMetaObject::invokeMethod("attachView", …)` to bind QML facades without a circular DLL link.
   - **6 core facades wired to real Krita APIs:** `KisThumbSidebarFacade`, `KisColorStudioFacade`, `KisLayersDrawerModel`, `KisBrushLibraryModel`, `KisTopBarFacade`, `KisActionsFacade`.
   - **Qt 6 Android guards & cleanup:** Removed `qt5AndroidDir` fallback from `packaging/android/apk/build.gradle` (0 matches remaining); kept `WRITE_EXTERNAL_STORAGE` scoped to `maxSdkVersion="28"`; verified JNI guards (`p3b_verify.py`: 23/23 Qt5-only, 0 violations).
   - **Runtime flag bridge:** `AnimaFeatureFlags.h` forwards `setEnableAnimaShell` into `AnimaHostController::setShellEnabled`.

## 3. Current Git State
| Item | Value |
|---|---|
| Remote | `https://github.com/wokeyfrokey/krita-anima.git` |
| Current Branch | `fix/engine-build-blockers` |
| HEAD Commit | `be039f9d2e` |
| Prior `main` Baseline | `8831bae41b` (tags: `v3.0.2`, `v3.0.0-alpha.1-ui`, `v2.9.9.5`, `v2.9.9`, `v2.5.0-handoff-ready`) |
| Working Tree | Clean |

## 4. Known Honest Limitations & Open Items
- **Compile-unverified C++:** `AnimaHostController` and the 6 wired facades were statically audited against on-disk Krita headers (`kis_node_model.h:130`, `KisResourceModel.h:32`, `kis_action_manager.h:67`) but have **not yet been compiled** with a real Qt 6 full-Krita toolchain.
- **Documented API limits:**
  - Brush size/flow external sync cannot be mirrored from the provider (no `sigSizeChanged`/`sigFlowChanged`).
  - `flipVertical()` remains signal-only (no vertical mirror action in Krita).
- **Deferred (Post-`v1.0.0.0.0`):**
  - Full `anima/*` brush engine math (taper, 4-step AA, post-correction).
  - Android Google Drive `/krita-anima` OAuth + `WorkManager` sync (`CloudSyncProvider`).
  - Live Godot `.tres` / `.tscn` asset bridge.
