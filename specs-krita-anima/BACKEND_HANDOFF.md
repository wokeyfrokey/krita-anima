# Backend Engineering Handoff Specification (`v2.5.0-handoff-ready`)

Single source of truth for wiring `krita-anima`'s locked, statically verified Qt 6 / QML UI (`org.krita.components`) to Krita's live C++ engine, platform APIs, and v2.5/v3.0 feature tracks.

> **Upstream Isolation Rule:** Keep all Anima facades and QML views strictly inside `qmlmodules/components/` (gated inside `if (QT_MAJOR_VERSION STREQUAL "6")`). Use `AnimaFeatureFlags.h` for runtime toggling and `AnimaBrushKeys.h` for `anima/*` brush parameters so `.kpp` and `.kra` files stay round-trip compatible with desktop Krita.

---

## 1. Live Host Mounting (`AnimaCanvasShell.qml`)

### Hosting Over `KisOpenGLCanvas2`
- Mount `qml/AnimaCanvasShell.qml` inside a translucent `KisQQuickWidget` layered directly over `KisOpenGLCanvas2` (`libs/ui/opengl/kis_opengl_canvas2.h`), gated behind `AnimaFeatureFlags::kDefaultEnableAnimaShell`.
- Inject all 18 `QML_ELEMENT` facade/model instances from the host controller (mirroring the wiring in `krita-anima-figma/preview/MockLauncher.qml`).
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
| 2 | `KisTopBarFacade` | `KisCanvasResourceProvider`, `KisActionManager`, active tool IDs | Bind `activeTool`, `activeColor`, `canvasOnly`, and toggle signals to host window |
| 3 | `KisThumbSidebarFacade` | `KisCanvasResourceProvider` (brush size, opacity, eraser), undo/redo stack | Bind `brushSize`, `brushOpacity`, `canUndo`, `canRedo`, `undo()`, `redo()`, `triggerEyedropper()` |
| 4 | `KisSelectionBarFacade` | `KisSelectionManager`, selection tool IDs (`freehand`, `rectangle`, `ellipse`, `automatic`) | Connect `selectMode()` and `triggerAction()` (`invert`, `feather`, `copy`, `cut`, `paste`, `clear`, `done`) |
| 5 | `KisTransformBarFacade` | `KisToolTransform` modes + Transform Mask creation | Connect `selectMode()`, `nonDestructiveMask`, and `triggerAction()` (`flip_h`, `flip_v`, `reset`, `apply`, `cancel`) |
| 6 | `KisLayersDrawerModel` | `KisNodeModel` (`libs/ui/kis_node_model.h`) + async `QQuickImageProvider` | Expose real layer tree roles, `thumbnailForRow(row)` via async provider, and smart layer creation (`paint`, `group`, `filter`, `vector`, `clone`, `colorize`) |
| 7 | `KisBrushLibraryModel` | `KisResourceModel` (paintop presets) + `plugins/paintops/libpaintop` `lager::` models | Load real `.kpp` presets, tag categories, stroke preview images, and bind Studio Drawer sliders to `lager::` state |
| 8 | `KisColorStudioFacade` | `kis_display_color_converter` + `KoColor` FG/BG + `.kpl` palette resources | Wire ICC color-managed Disc/Square selector view and real palette resource read/write |
| 9 | `KisEyedropperLoupeFacade` | `KisTouchHoldEventsPostponer` + `KisAsyncColorSamplerHelper` | Stream sampled pixel color + magnified crop texture while holding one finger on canvas |
| 10 | `KisAdjustmentsFacade` | `KisFilterRegistry` + `KisFilterLayer` creation | Trigger live filter preview and commit either destructively or as a non-destructive Filter Layer |
| 11 | `KisRadialMenuFacade` | `KisFavoriteResourceManager` + `QSettings` | Persist customizable 6 outer action slots and inner favorite-brush ring |
| 12 | `KisActionsFacade` | `QSettings` (`anima/uiScale`, `anima/pinDesktopPanels`), canvas view transforms, export pipeline | Wire `sigCropResizeRequested`, `sigFlipHorizontalRequested`, `sigFlipVerticalRequested`, `sigCanvasInfoRequested`, `sigExportRequested`, `sigPressureCurveRequested` |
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
- **Remaining Phase 1 C++ JNI migrations:** Update `"org/qtproject/qt5/android/QtNative"` strings in `libs/global/KisAndroidUtils.cpp`, `libs/global/KisAndroidExitInfo.cpp`, `libs/ui/KisMainWindow.cpp`, and `libs/ui/animation/KisAndroidMediaEncoderRunnable.cpp`.
- **Optional standalone `.sut` clean-room importer utility** (separate CLI tool outside core `libs/`).
