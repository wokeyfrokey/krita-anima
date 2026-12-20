# Backend Engineering Handoff Specification (`v2.5.0-handoff-ready`)

Single source of truth for wiring `krita-anima`'s locked, statically verified Qt 6 / QML UI (`org.krita.components`) to Krita's live C++ engine, platform APIs, and v2.5/v3.0 feature tracks.

> **Upstream Isolation Rule:** Keep all Anima facades and QML views strictly inside `qmlmodules/components/` (gated inside `if (QT_MAJOR_VERSION STREQUAL "6")`). Use `AnimaFeatureFlags.h` for runtime toggling and `AnimaBrushKeys.h` for `anima/*` brush parameters so `.kpp` and `.kra` files stay round-trip compatible with desktop Krita.

---

## 1. Live Host Mounting (`AnimaCanvasShell.qml`)

### Hosting Over `KisOpenGLCanvas2`
- Mount `qml/AnimaCanvasShell.qml` inside a translucent `KisQQuickWidget` layered directly over `KisOpenGLCanvas2` (`libs/ui/opengl/kis_opengl_canvas2.h`), gated behind `AnimaFeatureFlags::kDefaultEnableAnimaShell`.
- **Facade attachment (Phase 3B, supersedes the original "host injects all 18 facades" plan):** `libs/ui/AnimaHostController.{h,cpp}` (Qt 6 gated) is created by `KisMainWindow` right after `d->viewManager`. Facades self-register from their constructors via `AnimaHostController::registerFacade(this)` — a **meta-only** bridge (`QObject*` + `QMetaObject::invokeMethod("attachView", ...)`), so `kritaui` never links or names `kritaqmlcomponents` symbols (shared-library export cycle avoided; the only link edge stays `kritaqmlcomponents -> kritaui PRIVATE`). `AnimaHostController::attachShellRoot()` remains available for whole-tree discovery once the real shell mounts, and `rebindActiveView()` re-runs attachment on `KisViewManager::viewChanged`.
- **Go/No-Go Gate (from `MILESTONES.md`):** Measure Android GLES3 frame pacing, stylus-to-ink latency, and memory overhead. If `QQuickWidget` compositing stalls or steals input, move `KisOpenGLCanvasRenderer` (`libs/ui/opengl/KisOpenGLCanvasRenderer.h`) into a Qt 6 Qt Quick scene/underlay before shipping.

### Input Pass-Through & Routing Checklist
- [ ] **Canvas pass-through:** Transparent regions outside floating chrome (`TopBar`, `ThumbSidebar`, `PhoneBottomBar`, mode docks, popovers) forward pointer/touch/stylus events untouched to `KisOpenGLCanvas2`.
- [ ] **Stylus proximity & palm rejection:** Verify `tabletIsInProximity` in `libs/ui/input/KisInputEventsEater.h` suppresses accidental finger painting while the stylus is hovering.
- [ ] **Auto-dismiss:** Forward stylus canvas-down events outside open popovers to `AnimaCanvasShell.dismissAllPopovers()` (respecting `panelsPinned` on wide desktop screens `width >= 1280`).
- [ ] **Multi-finger touch gestures:** Confirm `krita/data/input/kritadefault.profile` (`[Touch Gestures]`) routes 2-finger tap (Undo), 3-finger tap (Redo), 4-finger tap (Canvas-Only), and simultaneous pinch/pan/rotate.

---

## 2. Facade → C++ Backend Wiring Matrix (All 18 Facades / Models)

| # | Facade / Model (`qmlmodules/components/`) | Real Krita Backend Target | Remaining Backend TODO |
| :---: | :--- | :--- | :--- |
| 1 | `KisGalleryModel` | Recent files list, `.kra` thumbnail extraction, `KisDocument` creation | Hook `QAbstractListModel` to Krita recent-file history and document factory |
| 2 | `KisTopBarFacade` | `KisCanvasResourceProvider`, `KisActionManager`, `KoToolManager`, `view_show_canvas_only` | **Wired (Phase 3B):** `attachView()` mirrors FG color, active tool (`activeToolId()`/`changedTool`, brush↔eraser via `eraserMode()`), and canvas-only toggle state; `activateTool()` switches brush/eraser through the live tool manager |
| 3 | `KisThumbSidebarFacade` | `KisCanvasResourceProvider` (opacity, eraser), `KUndo2Stack`, `KoToolManager` | **Wired (Phase 3B):** `attachView()` binds `canUndo/canRedo` from the document undo stack, `undo()`/`redo()` direct on `KUndo2Stack`, eyedropper → `switchToolRequested("KritaSelected/KisToolColorSampler")`, opacity read/write through the provider. **Limitation:** external brush-size/flow sync is unwireable — `KisCanvasResourceProvider` exposes no `sigSizeChanged`/`sigFlowChanged` signals, so size/flow stay facade-local until a backend signal exists |
| 4 | `KisSelectionBarFacade` | `KisSelectionManager`, selection tool IDs (`freehand`, `rectangle`, `ellipse`, `automatic`) | Connect `selectMode()` and `triggerAction()` (`invert`, `feather`, `copy`, `cut`, `paste`, `clear`, `done`) |
| 5 | `KisTransformBarFacade` | `KisToolTransform` modes + Transform Mask creation | Connect `selectMode()`, `nonDestructiveMask`, and `triggerAction()` (`flip_h`, `flip_v`, `reset`, `apply`, `cancel`) |
| 6 | `KisLayersDrawerModel` | `KisNodeModel` (`libs/ui/kis_node_model.h`) + `KisDummiesFacadeBase` | **Wired (Phase 3B):** `attachView()` builds an owned `KisNodeModel` bound via `setDummiesFacade(...)` (LayerBox recipe) with a `KisSelectionActionsAdapter`; live layer-tree rows/roles flow from the engine. **Remaining:** `thumbnailForRow(row)` async `QQuickImageProvider` and smart-layer creation commands still mock-backed |
| 7 | `KisBrushLibraryModel` | `KisResourceModel(PaintOpPresets)`, `KisPaintOpPreset`, provider preset slot | **Wired (Phase 3B):** `attachView()` populates real `.kpp` presets from `KisResourceModel` (roles `Qt::UserRole + KisAbstractResourceModel::{Id,Name,Location}`), selection → `provider->setPaintOpPreset()`, engine `sigPaintOpPresetChanged` mirrored back. **Remaining:** tag categories, stroke preview images, Studio Drawer `lager::` sliders |
| 8 | `KisColorStudioFacade` | `KisCanvasResourceProvider` FG/BG, `KoColor` | **Wired (Phase 3B):** `attachView()` seeds + listens to `sigFGColorChanged`/`sigBGColorChanged`; set/swap/applyHarmony write through via `slotSetFGColor`/`slotSetBGColor` (`KoColor` in `rgb8`), with a re-entrancy guard. **Remaining:** ICC-managed converter path, `.kpl` palette resource read/write |
| 9 | `KisEyedropperLoupeFacade` | `KisTouchHoldEventsPostponer` + `KisAsyncColorSamplerHelper` | Stream sampled pixel color + magnified crop texture while holding one finger on canvas |
| 10 | `KisAdjustmentsFacade` | `KisFilterRegistry` + `KisFilterLayer` creation | Trigger live filter preview and commit either destructively or as a non-destructive Filter Layer |
| 11 | `KisRadialMenuFacade` | `KisFavoriteResourceManager` + `QSettings` | Persist customizable 6 outer action slots and inner favorite-brush ring |
| 12 | `KisActionsFacade` | `QSettings` (`anima/uiScale`, `anima/pinDesktopPanels`), view actions, `KisCanvasController` | **Wired (Phase 3B):** `attachView()` routes save → `file_save` action (TouchDocker recipe: `KisActionManager::actionByName` first, view collection fallback), flip-horizontal → `mirror_canvas` toggle, rotate → `KisCanvasController::rotateCanvas`/`resetCanvasRotation`. **Limitations:** Krita has no vertical view mirror → `sigFlipVerticalRequested` stays signal-only; `sigCropResizeRequested`, `sigCanvasInfoRequested`, `sigExportRequested`, `sigPressureCurveRequested` still host TODO |
| 13 | `KisLegacyDialogBridge` | Native Krita Qt Widgets dialogs | Connect all 9 signals: `Configure Krita`, `Layer Properties`, `Layer Styles`, `Resource Manager`, `Gradient Editor`, `Pattern Selector`, `Animation Renderer`, `Color Management`, `Tablet Tester` |
| 14 | `KisToolOptionsFacade` | Active non-brush tool option widgets / configs | Expose real option descriptors for `shape`, `gradient`, `smart_patch`, `assistant`, `vector_path`, and `text` |
| 15 | `KisStudioModeFacade` | Shared `KisView` / `KisDocument` state | Optionally persist last active mode per document or session |
| 16 | `KisAnimationTimelineFacade` | `KisCanvasAnimationState` + `KisImageAnimationInterface` | Bind frame list, hold-frame spans, playhead scrubbing, playback timer, `insertFrameAt`, and Onion Skin configuration |
| 17 | `KisComicModeFacade` | Comic Panel Editing tool, `plugins/tools/svgtexttool`, `plugins/dockers/textproperties`, Colorize Mask, Assistants | Route `selectTool()`, `assistantsEnabled`, `updateColorizeMask()`, and `convertColorizeMaskToPaint()` |
| 18 | `KisSetupWizardFacade` | `QSettings` (`anima/setupCompleted`) | Wire `sigSetupCompleted` / `sigSetupSkipped` to transition directly to Gallery or active document |

---

## 3. v2.5 / v3.0 Feature Tracks Ready for Backend Engineers

### Track B — Brush Engine (`AnimaBrushKeys.h`)
Wire the reserved `anima/*` `KisPropertiesConfiguration` keys inside `kis_tool_freehand_helper` and `plugins/paintops/libpaintop`:
- `anima/taperStartLength` & `anima/taperEndLength` — stroke start/end taper curves.
- `anima/antiAliasingStep` — 4-step anti-aliasing (`None`, `Weak`, `Medium`, `Strong`) mapping to sharpness/threshold.
- `anima/postCorrection` — post-stroke smoothing pass after `TabletRelease`.
- Maintain strict round-trip compatibility so desktop Krita gracefully ignores unknown `anima/*` keys when opening `.kpp` or `.kra` files.

### Track C — Google Drive `/krita-anima` Cloud Sync (`CloudSyncProvider.h`)
- **Android:** Implement `CloudSyncProvider` behind Kotlin `Credential Manager` + `drive.file` scope + `WorkManager` background sync targeting `/krita-anima/{projects,brushes,palettes}`.
- **Desktop:** Implement a native browser OAuth counterpart sharing the same abstract `CloudSyncProvider` interface and `SyncState` enum.
- Bind `GalleryScreen.qml`'s hidden-by-default cloud status badge once a provider instance is injected.

### Future Parity Backlog
- **Draw-and-hold geometric shape snapping** in `libs/ui/tool/kis_tool_freehand*`.
- **Gallery drag-to-stack / folders** in `GalleryScreen.qml` + `KisGalleryModel`.
- **~~Remaining Phase 1 C++ JNI migrations~~ RESOLVED (Phase 3B audit, `fix/engine-build-blockers`):** all 23 live `QAndroidJniObject` / `org.qtproject.qt5` occurrences across `libs/global/KisAndroidUtils.cpp`, `libs/global/KisAndroidExitInfo.cpp`, `libs/ui/KisMainWindow.cpp`, and `libs/ui/animation/KisAndroidMediaEncoderRunnable.cpp` are provably inside Qt 5 `#else` fallback regions (0 violations); the Qt 6 branches already use `QJniObject` / `org.krita.app`. No migration work remains — do not "fix" these guarded Qt 5 strings.
- **Optional standalone `.sut` clean-room importer utility** (separate CLI tool outside core `libs/`).
