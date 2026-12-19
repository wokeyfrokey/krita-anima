# Figma-to-QML Component Mapping (`krita-anima`)

> All Figma frames and components map strictly to **Qt 6 / QML** (`org.krita.components` or new mobile QML modules) and C++/`lager::` ViewModels — never to `.ui` / `QtWidgets`.

| Figma Page | Figma Frame / Component | Target QML File / Component | Backing C++ / `lager::` Model / Existing Class | Target Phase |
| :--- | :--- | :--- | :--- | :--- |
| `01_Primitives` | Icon Button (`44–48dp`) | `qmlmodules/components/qml/button/GroupButton.qml` | `KisTheme` (`qmlmodules/components/KisTheme.h`) | Phase 2 MVP |
| `01_Primitives` | Vertical Slider + Numeric Badge | `qmlmodules/components/qml/DoubleSliderSpinBox.qml` / `overlays/SliderOverlay.qml` | `KisNumParser`, `KisCanvasResourceProvider` | Phase 2 MVP |
| `01_Primitives` | Transient Popover Container | `qmlmodules/components/qml/PopupBase.qml` | `KisQmlPopupWidgetManager` (`qmlmodules/components/`) | Phase 2 MVP |
| `02_MVP_Slice` | Gallery / Welcome Screen + New Canvas Sheet | `qmlmodules/components/qml/GalleryScreen.qml` *(new)* | `QAbstractListModel` replacing `KisWelcomePageWidget` (`libs/ui/KisWelcomePageWidget.h`) | Phase 2 MVP |
| `02_MVP_Slice` | Floating Top Bar (Left + Right clusters) | `qmlmodules/components/qml/FloatingTopBar.qml` *(new)* | `KisViewManager` action facade (`krita/krita.action`) | Phase 2 MVP |
| `02_MVP_Slice` | Flippable Edge Thumb Sidebar | `qmlmodules/components/qml/ThumbSidebar.qml` *(new)* | `KisCanvasResourceProvider`, `KisTouchGestureAction` | Phase 2 MVP |
| `02_MVP_Slice` | Layers Drawer (thumbnails, reorder, blend/opacity) | `qmlmodules/components/qml/LayersDrawer.qml` *(new)* | `KisNodeModel` (`libs/ui/kis_node_model.h`) | Phase 2 MVP |
| `03_Popovers_Studios` | Brush Library & Studio Popover | `qmlmodules/components/qml/BrushStudioPopover.qml` *(new)*, `ResourceView.qml` | Existing `lager::` paintop models (`plugins/paintops/libpaintop/`) | Phase 4 |
| `03_Popovers_Studios` | Color Studio Popover + Detachable Mini-Palette | `qmlmodules/components/qml/ColorStudioPopover.qml` *(new)* | `kis_display_color_converter`, `KisVisualColorSelector` backend | Phase 4 |
| `03_Popovers_Studios` | Radial Quick Menu | `qmlmodules/components/qml/RadialQuickMenu.qml` *(new)* | Replacement for `KisPopupPalette` (`libs/ui/kis_popup_palette.h`), `KisFavoriteResourceManager` | Phase 4 |
| `03_Popovers_Studios` | Finger Eyedropper Loupe | `qmlmodules/components/qml/ColorLoupeOverlay.qml` *(new)* | `KisTouchHoldEventsPostponer` (`libs/ui/input/KisTouchHoldEventsPostponer.h`), `KisAsyncColorSamplerHelper` | Phase 4 |
| `04_Adaptive_Phone` | Compact Bottom Toolbar | `qmlmodules/components/qml/PhoneBottomBar.qml` *(new)* | `KisTheme` breakpoint tokens (`< 600dp`) | Phase 5 |
| `04_Adaptive_Phone` | Swipe-Down Bottom Sheet | `qmlmodules/components/qml/BottomSheet.qml` *(new)* | Shared wrapper for Layers, Brush, Color, Adjustments in Phone Mode | Phase 5 |
| `05_Power_Features` | Filter Layer Bottom Slider Bar | `qmlmodules/components/qml/FilterBar.qml` *(new)* | Non-destructive filter layer/mask config in `libs/image/filter/` | Phase 5 |
| `05_Power_Features` | Vector / Text Contextual Top Bar & Sheet | `plugins/dockers/textproperties/qml/TextProperties.qml` *(existing)* | Existing QML pilot (`44 .qml` files) | Phase 4–5 |
| `05_Power_Features` | Collapsible Animation Filmstrip Bar | `qmlmodules/components/qml/AnimationBar.qml` *(new)* | `KisCanvasAnimationState` (`libs/ui/canvas/KisCanvasAnimationState.h`) | Phase 5 |
| `05_Power_Features` | Transform Pill Bar + Mask Toggle | `qmlmodules/components/qml/TransformPillBar.qml` *(new)* | Transform tool modes + Transform Mask toggle | Phase 5 |
| `05_Power_Features` | Drawing Guides / Assistants Handles | `qmlmodules/components/qml/AssistantHandleOverlay.qml` *(new)* | `plugins/assistants/` | Phase 5 |
