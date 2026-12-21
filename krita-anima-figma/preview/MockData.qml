/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
pragma Singleton
import QtQuick

/**
 * Zero-compile mock data and QML facade instances mirroring the C++
 * QML_ELEMENT facades inside qmlmodules/components/ for desktop qml6 previewing.
 */
QtObject {
    id: mock

    // Callback wired by MockLauncher to surface transient toast feedback
    // Simulated artwork canvas behind the launcher viewport (NOT UI chrome).
    // These literals live here under the same doctrine as paletteSwatches:
    // they fake document content, so they stay out of kis-theme-tokens.json
    // and out of the check-ui-parity.py scan set (MockData.qml is not scanned).
    readonly property color canvasPaper: "#F7F7FA"
    readonly property color canvasGridDark: "#1E222B"
    readonly property color canvasGridA: "#2B2B34"
    readonly property color canvasGridB: "#22222A"
    readonly property color canvasGridLine: "#330A84FF"

    property var toastHandler: function(msg) { console.log("[Toast]", msg) }
    // Canvas rotation state driven by ActionsPopover rotate controls.
    property int canvasRotation: 0

    function notify(msg) {
        if (toastHandler) {
            toastHandler(msg)
        }
    }

    // -----------------------------------------------------------------------
    // 1. Gallery / Welcome Screen Mock (KisGalleryModel)
    // -----------------------------------------------------------------------
    property ListModel galleryModel: ListModel {
        id: galleryList
        property var canvasPresets: [
            { id: "screen", label: "Screen Size", width: 2560, height: 1600, dpi: 144 },
            { id: "square", label: "Square",      width: 2048, height: 2048, dpi: 300 },
            { id: "a4",     label: "A4 Print",    width: 2480, height: 3508, dpi: 300 },
            { id: "4k",     label: "4K Cinema",   width: 3840, height: 2160, dpi: 144 },
            { id: "custom", label: "Custom…",     width: 1920, height: 1080, dpi: 300 }
        ]
        readonly property var colorSpaceOptions: ["sRGB", "Display P3", "Adobe RGB", "CMYK", "Grayscale"]
        readonly property var bitDepthOptions: ["8-bit", "16-bit", "32-bit float"]

        ListElement { title: "Hero Character Study"; filePath: "mock://char_04.kra"; resolutionLabel: "3840 × 2160 • 300 DPI • 2m ago"; aspectRatio: 1.6; thumbnailUrl: ""; stackCount: 0 }
        ListElement { title: "Forest Concept Pack"; filePath: "mock://forest.kra"; resolutionLabel: "Stack (4 artworks) • Yesterday"; aspectRatio: 1.78; thumbnailUrl: ""; stackCount: 4 }
        ListElement { title: "Run Cycle Rough"; filePath: "mock://run_cycle.kra"; resolutionLabel: "1920 × 1080 • 24 FPS • 2d ago"; aspectRatio: 0.71; thumbnailUrl: ""; stackCount: 0 }
        ListElement { title: "Poster Layout CMYK"; filePath: "mock://poster_cmyk.kra"; resolutionLabel: "A4 • 300 DPI • CMYK 16-bit"; aspectRatio: 1.0; thumbnailUrl: ""; stackCount: 0 }
        ListElement { title: "Mecha Lineart Ink"; filePath: "mock://mecha_ink.kra"; resolutionLabel: "2048 × 2048 • 300 DPI"; aspectRatio: 1.78; thumbnailUrl: ""; stackCount: 0 }
        ListElement { title: "Color Script Thumbnails"; filePath: "mock://color_script.kra"; resolutionLabel: "Stack (6 artworks) • 1w ago"; aspectRatio: 1.0; thumbnailUrl: ""; stackCount: 6 }

        function openDocument(path) { mock.notify("Opening " + path) }
        function createCanvasFromPreset(id, w, h, dpi, colorSpace, bitDepth) {
            const space = (colorSpace === undefined || colorSpace.length === 0) ? "sRGB" : colorSpace
            const depth = (bitDepth === undefined || bitDepth.length === 0) ? "8-bit" : bitDepth
            mock.notify("New Canvas: " + w + "×" + h + " @ " + dpi + " DPI · " + space + " " + depth)
        }
    }

    // -----------------------------------------------------------------------
    // 2. Thumb Sidebar Mock (KisThumbSidebarFacade)
    // -----------------------------------------------------------------------
    property QtObject thumbSidebarFacade: QtObject {
        property real brushSize: 36
        property real brushOpacity: 0.85
        property bool eraserMode: false
        property bool canUndo: true
        property bool canRedo: true
        property bool alignRight: false

        function triggerEyedropper() {
            mock.loupeFacade.beginSampling(Qt.point(520, 380), mock.colorFacade.foregroundColor)
            mock.notify("Eyedropper Active")
        }
        function undo() { mock.notify("Undid Paint Stroke") }
        function redo() { mock.notify("Redid Paint Stroke") }
        function toggleEraserMode() {
            eraserMode = !eraserMode
            mock.notify(eraserMode ? "Eraser Mode On" : "Brush Mode On")
        }
    }

    // -----------------------------------------------------------------------
    // 3. Layers Drawer Mock (KisLayersDrawerModel)
    // -----------------------------------------------------------------------
    property ListModel layersModel: ListModel {
        id: layersList
        property int activeRow: 1
        property bool drawerOpen: false
        property var blendModes: ["Normal", "Multiply", "Screen", "Overlay", "Darken", "Lighten", "Color Dodge", "Color Burn", "Soft Light", "Hard Light", "Add"]

        ListElement { name: "Highlights";   active: false; visible: true;  opacity: 0.72; locked: false; alphaLocked: false; inheritAlpha: false; blendMode: "Screen" }
        ListElement { name: "Lineart";      active: true;  visible: true;  opacity: 1.00; locked: false; alphaLocked: true;  inheritAlpha: false; blendMode: "Multiply" }
        ListElement { name: "Midtones";     active: false; visible: true;  opacity: 0.90; locked: false; alphaLocked: false; inheritAlpha: false; blendMode: "Normal" }
        ListElement { name: "Rough Sketch"; active: false; visible: false; opacity: 0.45; locked: true;  alphaLocked: false; inheritAlpha: false; blendMode: "Normal" }
        ListElement { name: "Background";   active: false; visible: true;  opacity: 1.00; locked: true;  alphaLocked: false; inheritAlpha: true;  blendMode: "Normal" }

        function dismissOnCanvasTouch() { drawerOpen = false }
        function selectLayer(row) {
            for (let i = 0; i < count; i++) setProperty(i, "active", i === row)
            activeRow = row
        }
        function toggleVisibility(row) { setProperty(row, "visible", !get(row).visible) }
        function toggleLock(row) { setProperty(row, "locked", !get(row).locked) }
        function toggleAlphaLock(row) {
            const next = !get(row).alphaLocked
            setProperty(row, "alphaLocked", next)
            mock.notify(next ? "Alpha Lock On" : "Alpha Lock Off")
        }
        function toggleInheritAlpha(row) {
            const next = !get(row).inheritAlpha
            setProperty(row, "inheritAlpha", next)
            mock.notify(next ? "Inherit Alpha On" : "Inherit Alpha Off")
        }
        function setLayerBlendMode(row, mode) {
            setProperty(row, "blendMode", mode)
            mock.notify("Blend Mode: " + mode)
        }
        function setLayerOpacity(row, opacity) { setProperty(row, "opacity", opacity) }
        function duplicateLayer(row) {
            const src = get(row)
            insert(row, { name: src.name + " Copy", active: false, visible: src.visible, opacity: src.opacity, locked: false, alphaLocked: src.alphaLocked, blendMode: src.blendMode })
            mock.notify("Duplicated " + src.name)
        }
        function deleteLayer(row) {
            if (count > 1) {
                const nm = get(row).name
                remove(row)
                mock.notify("Deleted " + nm)
            }
        }
        function moveLayer(fromRow, toRow) {
            if (fromRow !== toRow && fromRow >= 0 && toRow >= 0 && toRow < count) {
                move(fromRow, toRow, 1)
            }
        }
        function addLayer(layerType) {
            const isMask = layerType === "paint_mask" || layerType === "filter_mask" || layerType === "transform_mask"
            insert(0, { name: isMask ? layerType.replace("_", " ").replace(/^./, function(c) { return c.toUpperCase() }) : "New " + layerType,
                        active: false, visible: true, opacity: 1.0, locked: false, alphaLocked: false, inheritAlpha: false, blendMode: "Normal" })
            mock.notify(isMask ? "Mask added to active layer" : "Added " + layerType + " layer")
        }
        function thumbnailForRow(row) { return "" }
    }

    // -----------------------------------------------------------------------
    // 4. Brush Library & Studio Mock (KisBrushLibraryModel)
    // -----------------------------------------------------------------------
    property ListModel brushModel: ListModel {
        id: brushList
        property var categories: ["All", "Sketch", "Ink", "Paint", "Smudge", "Texture"]
        property string activeCategory: "All"
        property string activePresetId: "ink_gpen"
        property string activeEngineId: "pixelbrush"
        property var studioTabs: ["Stroke Path", "Stabilization", "Dynamics", "Grain", "Shape"]
        readonly property var tipShapes: ["Round", "Flat", "Chalk", "Rake"]
        property bool popoverOpen: false
        property bool studioOpen: false
        // Mirrors KisBrushLibraryModel::m_studioParams (tab/key -> raw value).
        // Replaced immutably so QML bindings that read studioParameter() refresh.
        property var studioStore: ({})

        ListElement { presetId: "sketch_hb";     name: "Soft Pencil HB"; category: "Sketch"; engineId: "pixelbrush"; strokePreviewUrl: "" }
        ListElement { presetId: "ink_gpen";      name: "Clean G-Pen";    category: "Ink";    engineId: "pixelbrush"; strokePreviewUrl: "" }
        ListElement { presetId: "paint_opaque";  name: "Opaque Round";   category: "Paint";  engineId: "colorsmudge"; strokePreviewUrl: "" }
        ListElement { presetId: "smudge_blend";  name: "Wet Smudge";     category: "Smudge"; engineId: "colorsmudge"; strokePreviewUrl: "" }
        ListElement { presetId: "tex_charcoal";  name: "Grain Charcoal"; category: "Texture"; engineId: "pixelbrush"; strokePreviewUrl: "" }

        function selectPreset(id) {
            activePresetId = id
            mock.notify("Brush: " + id)
        }
        function openStudioForPreset(id) {
            activePresetId = id
            studioOpen = true
        }
        function dismissOnCanvasTouch() {
            popoverOpen = false
            studioOpen = false
        }
        function setStudioParameter(tab, key, val) {
            const next = Object.assign({}, studioStore)
            next[tab + "/" + key] = val
            studioStore = next
            mock.notify(tab + " · " + key + " = " + Math.round(val * 100) + "%")
        }
        function studioParameter(tab, key) {
            const stored = studioStore[tab + "/" + key]
            if (stored !== undefined)
                return stored
            if (key === "spacing") return 0.2
            if (key === "flow") return 0.9
            if (key === "tip") return 0.0
            return 0.5
        }
    }

    // -----------------------------------------------------------------------
    // 5. Color Studio Mock (KisColorStudioFacade)
    // -----------------------------------------------------------------------
    property QtObject colorFacade: QtObject {
        property color foregroundColor: "#0A84FF"
        property color backgroundColor: "#F2F2F7"
        property string activeTab: "Disc"
        property string harmonyRule: "Complementary"
        property var harmonyRules: ["Complementary", "Analogous", "Triadic", "Split Complementary"]
        property var paletteSwatches: ["#F2F2F7", "#98989D", "#0A84FF", "#3CCB7F", "#F5B841", "#F06464", "#9B72FF", "#2A2A32"]
        property bool popoverOpen: false
        property bool miniPaletteDetached: false

        function swapColors() {
            const tmp = foregroundColor
            foregroundColor = backgroundColor
            backgroundColor = tmp
        }
        function harmonyColors() { return ["#0A84FF", "#FFA84D", "#3CCB7F"] }
        function setPaletteSwatches(swatches) { paletteSwatches = swatches }
        function dismissOnCanvasTouch() { popoverOpen = false }
        // Qt 6.8 QML Color: hsvHue/hsvSaturation/hsvValue are normalized
        // [0,1]; alpha must be parsed from the #AARRGGBB string form.
        function currentHue() { return foregroundColor.hsvHue * 360 }
        function currentSaturation() { return foregroundColor.hsvSaturation }
        function currentValue() { return foregroundColor.hsvValue }
        function currentAlpha() {
            const s = foregroundColor.toString()
            return s.length === 9 ? parseInt(s.substring(1, 3), 16) / 255 : 1.0
        }
        function setColorHsv(hueDegrees, saturation, value, alpha) {
            let h = hueDegrees % 360
            if (h < 0) h += 360
            const s = Math.max(0, Math.min(1, saturation))
            const v = Math.max(0, Math.min(1, value))
            const a = alpha === undefined ? 1.0 : Math.max(0, Math.min(1, alpha))
            // HSV -> RGB (mirrors QColor::fromHsvF on the C++ facade).
            const i = Math.floor(h / 60)
            const f = h / 60 - i
            const p = v * (1 - s)
            const q = v * (1 - f * s)
            const t = v * (1 - (1 - f) * s)
            let r = v, g = v, b = v
            if (i === 0)      { r = v; g = t; b = p }
            else if (i === 1) { r = q; g = v; b = p }
            else if (i === 2) { r = p; g = v; b = t }
            else if (i === 3) { r = p; g = q; b = v }
            else if (i === 4) { r = t; g = p; b = v }
            else              { r = v; g = p; b = q }
            foregroundColor = Qt.rgba(r, g, b, a)
        }
    }

    // -----------------------------------------------------------------------
    // 6. Radial Quick Menu Mock (KisRadialMenuFacade)
    // -----------------------------------------------------------------------
    property QtObject radialMenuFacade: QtObject {
        property bool menuOpen: false
        property point anchorPoint: Qt.point(590, 410)
        property var actionSlots: [
            { id: "flip_horizontal",  label: "Flip H" },
            { id: "alpha_lock",       label: "Alpha Lock" },
            { id: "clear_layer",      label: "Clear" },
            { id: "merge_down",       label: "Merge" },
            { id: "copy_canvas",      label: "Copy All" },
            { id: "reference_toggle", label: "Ref Toggle" }
        ]
        property var favoriteBrushes: [
            { presetId: "fav_1", label: "1" },
            { presetId: "fav_2", label: "2" },
            { presetId: "fav_3", label: "3" },
            { presetId: "fav_4", label: "4" },
            { presetId: "fav_5", label: "5" },
            { presetId: "fav_6", label: "6" }
        ]
        function openAt(pt) { anchorPoint = pt; menuOpen = true }
        function dismiss() { menuOpen = false }
        function setActionSlots(slots) { actionSlots = slots }
        function setFavoriteBrushes(brushes) { favoriteBrushes = brushes }
        function triggerSlot(id) { mock.notify("Quick Menu: " + id); menuOpen = false }
        function selectFavoriteBrush(id) { mock.notify("Favorite Brush: " + id); menuOpen = false }
    }

    // -----------------------------------------------------------------------
    // 7. Eyedropper Loupe Mock (KisEyedropperLoupeFacade)
    // -----------------------------------------------------------------------
    property QtObject loupeFacade: QtObject {
        property bool active: false
        property point touchPoint: Qt.point(520, 380)
        property color sampledColor: "#3CCB7F"
        property color previousColor: "#0A84FF"
        property real verticalOffsetDp: 76

        function beginSampling(pt, prev) { touchPoint = pt; previousColor = prev; active = true }
        function updateSampling(pt, color) { touchPoint = pt; sampledColor = color }
        function commitSampling() { active = false; mock.colorFacade.foregroundColor = sampledColor }
        function cancelSampling() { active = false }
    }

    // -----------------------------------------------------------------------
    // 8. TopBar / Actions / Adjustments / Selection / Transform / ToolOptions
    // -----------------------------------------------------------------------
    property QtObject topBarFacade: QtObject {
        property string activeTool: "brush"
        property color activeColor: mock.colorFacade.foregroundColor
        property bool canvasOnly: false
        property var onGalleryRequested: null

        function requestGallery() { if (onGalleryRequested) onGalleryRequested() }
        function toggleActions() { mock.actionsFacade.popoverOpen = !mock.actionsFacade.popoverOpen }
        function toggleAdjustments() { mock.adjustmentsFacade.popoverOpen = !mock.adjustmentsFacade.popoverOpen }
        function toggleSelection() { mock.selectionFacade.active = !mock.selectionFacade.active }
        function toggleTransform() { mock.transformFacade.active = !mock.transformFacade.active }
        function activateTool(toolId) {
            if (activeTool === toolId) mock.brushModel.popoverOpen = !mock.brushModel.popoverOpen
            else activeTool = toolId
        }
        function toggleLayers() { mock.layersModel.drawerOpen = !mock.layersModel.drawerOpen }
        function toggleColor() { mock.colorFacade.popoverOpen = !mock.colorFacade.popoverOpen }
    }

    property QtObject actionsFacade: QtObject {
        property bool popoverOpen: false
        property string activeTab: "Canvas"
        property bool referenceVisible: false
        property bool guidesVisible: false
        property bool softProofEnabled: false
        property bool transparentBackground: false
        property bool sidebarOnRight: false
        property bool touchGesturesEnabled: true
        property real uiScale: 1.0
        property bool pinDesktopPanels: false
        property string docTitle: "Character Study 04"
        property string docAuthor: "Anima Studio"
        property string docNotes: "WIP lineart pass"

        onSidebarOnRightChanged: mock.thumbSidebarFacade.alignRight = sidebarOnRight

        function setUiScale(val) {
            const clamped = Math.max(0.75, Math.min(1.50, Math.round(val * 20) / 20))
            if (Math.abs(uiScale - clamped) > 0.001) {
                uiScale = clamped
                mock.notify("UI Scale: " + Math.round(clamped * 100) + "%")
            }
        }
        function requestCropResize() { mock.notify("Crop / Resize"); dismiss() }
        function flipHorizontal() { mock.notify("Flipped Horizontal") }
        function flipVertical() { mock.notify("Flipped Vertical") }
        function requestCanvasInfo() { mock.notify("2560 × 1600 · sRGB 8-bit"); dismiss() }
        function saveDocument() { mock.notify("Document saved (.kra)") }
        function saveDocumentMetadata() {
            mock.notify("Metadata saved: " + docTitle + " · " + docAuthor)
        }
        function rotateCanvas(deg) {
            if (deg === -90 || deg === 90 || deg === 0) {
                mock.canvasRotation = deg === 0 ? 0 : (mock.canvasRotation + deg + 360) % 360
                mock.notify(deg === 0 ? "Rotation reset" : "Canvas rotated " + deg + "°")
            }
        }
        function exportDocument(fmt) { mock.notify("Exporting " + fmt.toUpperCase()); dismiss() }
        function openPressureCurve() { mock.notify("Stylus Pressure Curve"); dismiss() }
        function dismiss() { popoverOpen = false }
    }

    property QtObject adjustmentsFacade: QtObject {
        property bool popoverOpen: false
        property bool browserOpen: false
        property var adjustments: [
            { id: "hue_sat",             label: "Hue / Saturation" },
            { id: "curves",              label: "Color Curves" },
            { id: "brightness_contrast", label: "Brightness / Contrast" },
            { id: "levels",              label: "Levels" },
            { id: "gaussian_blur",       label: "Gaussian Blur" },
            { id: "motion_blur",         label: "Motion Blur" },
            { id: "sharpen",             label: "Sharpen" },
            { id: "halftone",            label: "Halftone / Screentone" },
            { id: "liquify",             label: "Liquify" }
        ]
        readonly property var filterGroups: [
            { category: "Adjust",         filters: [
                { id: "color_balance",            label: "Color Balance" },
                { id: "hue_saturation_lightness", label: "Hue / Saturation / Lightness" },
                { id: "invert",                   label: "Invert" },
                { id: "equalize",                 label: "Equalize" } ] },
            { category: "Artistic",       filters: [
                { id: "halftone_filter",          label: "Halftone" },
                { id: "brushifier",               label: "Brushizer" },
                { id: "cmyb_halftones",           label: "CMYB HalfTones" },
                { id: "oil_painting",             label: "Oilpaint" } ] },
            { category: "Blur",           filters: [
                { id: "box_blur",                 label: "Box Blur" },
                { id: "radial_blur",              label: "Radial Blur" },
                { id: "smart_blur",               label: "Smart Blur" },
                { id: "zoom_blur",                label: "Zoom Blur" } ] },
            { category: "Colors",         filters: [
                { id: "color_to_alpha",           label: "Color to Alpha" },
                { id: "desaturate",               label: "Desaturate" },
                { id: "channel_mixer",            label: "Channel Mixer" },
                { id: "small_hue_change",         label: "Small Hue Changes" } ] },
            { category: "Edge Detection", filters: [
                { id: "find_edges",               label: "Find Edges" },
                { id: "emboss",                   label: "Emboss" },
                { id: "contour",                  label: "Contour" },
                { id: "edge_operators",           label: "Edge Operators" } ] },
            { category: "Enhance",        filters: [
                { id: "despeckle",                label: "Despeckle" },
                { id: "noise_reduction",          label: "Noise Reduction" },
                { id: "uniformity",               label: "Uniformity" },
                { id: "histogram_comparison",     label: "Histogram Comparison" } ] },
            { category: "Map",            filters: [
                { id: "bump_map",                 label: "Bump Map" },
                { id: "cubic_mapping",            label: "Cubic Mapping" },
                { id: "perspective_map",          label: "Perspective" },
                { id: "sinus_waving",             label: "Sinus Waving Distortion" } ] },
            { category: "Other",          filters: [
                { id: "offset",                   label: "Offset" },
                { id: "crop_and_resize",          label: "Crop and Resize" },
                { id: "random_path",              label: "Random Path" },
                { id: "convert_16_to_8",          label: "Convert 16-to-8-bit Layer" } ] }
        ]
        property string activeAdjustmentId: ""
        property string activeAdjustmentLabel: ""
        property real intensity: 0.5
        property bool addAsFilterLayer: true

        function selectAdjustment(id) {
            for (let i = 0; i < adjustments.length; i++) {
                if (adjustments[i].id === id) {
                    activeAdjustmentId = id
                    activeAdjustmentLabel = adjustments[i].label
                    browserOpen = false
                    popoverOpen = false
                    return
                }
            }
        }
        function applyActiveAdjustment() {
            mock.notify("Applied " + activeAdjustmentLabel + (addAsFilterLayer ? " (Filter Layer)" : ""))
            activeAdjustmentId = ""
            activeAdjustmentLabel = ""
        }
        function cancelActiveAdjustment() { activeAdjustmentId = ""; activeAdjustmentLabel = "" }
        function openBrowser() { browserOpen = true }
        function closeBrowser() { browserOpen = false }
        function selectMoreFilter(filterId, label) {
            browserOpen = false
            popoverOpen = false
            mock.notify("Filter: " + label + " (host dialog)")
        }
        function dismiss() { popoverOpen = false }
    }

    property QtObject selectionFacade: QtObject {
        property bool active: false
        property string activeMode: "freehand"
        function selectMode(mode) { activeMode = mode }
        function triggerAction(id) {
            mock.notify("Selection: " + id)
            if (id === "done") active = false
        }
    }

    property QtObject transformFacade: QtObject {
        property bool active: false
        property string activeMode: "freeform"
        property bool nonDestructiveMask: false
        function selectMode(mode) { activeMode = mode }
        function triggerAction(id) {
            mock.notify("Transform: " + id + (nonDestructiveMask ? " (Mask)" : ""))
            if (id === "apply" || id === "cancel") active = false
        }
    }

    property QtObject legacyDialogBridge: QtObject {
        function openConfigureKrita() { mock.notify("Dialog: Configure Krita") }
        function openLayerProperties() { mock.notify("Dialog: Layer Properties") }
        function openLayerStyles() { mock.notify("Dialog: Layer Styles") }
        function openResourceManager() { mock.notify("Dialog: Resource Manager") }
        function openGradientEditor() { mock.notify("Dialog: Gradient Editor") }
        function openPatternSelector() { mock.notify("Dialog: Pattern Selector") }
        function openAnimationRenderer() { mock.notify("Dialog: Animation Renderer") }
        function openColorManagement() { mock.notify("Dialog: Color Management") }
        function openTabletTester() { mock.notify("Dialog: Tablet Tester") }
    }

    property QtObject toolOptionsFacade: QtObject {
        property bool popoverOpen: false
        property string activeToolId: "shape"
        property string activeToolTitle: "Shape Options"
        property var options: [
            { key: "fill_enabled", label: "Fill Shape", type: "toggle", value: false },
            { key: "stroke_width", label: "Outline Thickness", type: "slider", value: 0.3 },
            { key: "keep_vector",  label: "Keep as Vector", type: "toggle", value: true }
        ]
        function updateOption(key, val) {
            const next = options.slice()
            for (let i = 0; i < next.length; i++) {
                if (next[i].key === key) {
                    next[i] = { key: next[i].key, label: next[i].label, type: next[i].type, value: val }
                    break
                }
            }
            options = next
            mock.notify("Tool Option: " + key + " = " + val)
        }
        function setOptions(newOptions) { options = newOptions }
        function dismiss() { popoverOpen = false }
    }

    property QtObject studioModeFacade: QtObject {
        property int activeMode: 0 // 0 = Illustration, 1 = Animation, 2 = Comic
        property bool v2ModesEnabled: true
    }

    property QtObject timelineFacade: QtObject {
        property int currentFrame: 0
        property int totalFrames: frames.length
        property int fps: 12
        property bool playing: false
        property bool looping: true
        property bool collapsed: false
        property bool onionSkinOpen: false
        property bool onionSkinEnabled: true
        property int onionPastFrames: 2
        property int onionFutureFrames: 1
        property real onionOpacity: 0.4
        property bool onionTintEnabled: true
        property var frames: [
            { index: 0, isKey: true,  holdSpan: 2, label: "1" },
            { index: 1, isKey: false, holdSpan: 1, label: "2" },
            { index: 2, isKey: true,  holdSpan: 1, label: "3" },
            { index: 3, isKey: true,  holdSpan: 3, label: "4" },
            { index: 4, isKey: false, holdSpan: 1, label: "5" },
            { index: 5, isKey: false, holdSpan: 1, label: "6" }
        ]

        onOnionPastFramesChanged: {
            const clamped = Math.max(0, Math.min(6, onionPastFrames))
            if (onionPastFrames !== clamped) onionPastFrames = clamped
        }
        onOnionFutureFramesChanged: {
            const clamped = Math.max(0, Math.min(6, onionFutureFrames))
            if (onionFutureFrames !== clamped) onionFutureFrames = clamped
        }

        function insertFrameAt(insertPos, isKey, holdSpan) {
            const next = frames.slice()
            const pos = Math.max(0, Math.min(insertPos, next.length))
            next.splice(pos, 0, { index: pos, isKey: isKey, holdSpan: Math.max(1, holdSpan), label: String(pos + 1) })
            for (let i = 0; i < next.length; i++) {
                next[i] = { index: i, isKey: next[i].isKey, holdSpan: next[i].holdSpan, label: String(i + 1) }
            }
            frames = next
            currentFrame = pos
        }

        function togglePlay() { playing = !playing; mock.notify(playing ? "Playing" : "Paused") }
        function prevFrame() { currentFrame = currentFrame > 0 ? currentFrame - 1 : (looping ? frames.length - 1 : 0) }
        function nextFrame() { currentFrame = (currentFrame + 1 < frames.length) ? currentFrame + 1 : (looping ? 0 : currentFrame) }
        function addBlankFrame() {
            insertFrameAt(currentFrame + 1, true, 1)
            mock.notify("Added Blank Frame")
        }
        function duplicateCurrentFrame() {
            const src = (currentFrame >= 0 && currentFrame < frames.length) ? frames[currentFrame] : { isKey: true, holdSpan: 1 }
            insertFrameAt(currentFrame + 1, src.isKey, src.holdSpan)
            mock.notify("Duplicated Frame")
        }
        function deleteCurrentFrame() {
            if (frames.length <= 1 || currentFrame < 0 || currentFrame >= frames.length) return
            const next = frames.slice()
            next.splice(currentFrame, 1)
            for (let i = 0; i < next.length; i++) {
                next[i] = { index: i, isKey: next[i].isKey, holdSpan: next[i].holdSpan, label: String(i + 1) }
            }
            frames = next
            currentFrame = Math.max(0, Math.min(currentFrame, next.length - 1))
            mock.notify("Deleted Frame")
        }
        function cycleFps() { fps = fps === 12 ? 24 : (fps === 24 ? 30 : 12); mock.notify("FPS: " + fps) }
        function toggleOnionSkinPopover() { onionSkinOpen = !onionSkinOpen }
    }

    property QtObject comicFacade: QtObject {
        property string activeComicTool: "panel_cut"
        property bool assistantsEnabled: false
        property bool colorizeMaskActive: false

        function selectTool(toolId) { activeComicTool = toolId; mock.notify("Comic Tool: " + toolId) }
        function updateColorizeMask() { mock.notify("Colorize Mask Updated") }
        function convertColorizeMaskToPaint() { mock.notify("Converted Colorize Mask to Paint Layer") }
    }

    property QtObject setupWizardFacade: QtObject {
        property bool completed: true // Defaults true in preview so Canvas Shell opens immediately
        property int currentStep: 0
        readonly property int totalSteps: 4

        function nextStep() {
            if (currentStep < totalSteps - 1) currentStep++
            else completeWizard()
        }
        function prevStep() {
            if (currentStep > 0) currentStep--
        }
        function skipWizard() { completed = true; mock.notify("Setup Skipped") }
        function completeWizard() { completed = true; mock.notify("Setup Complete — Ready to Draw") }
        function resetWizard() { currentStep = 0; completed = false }
    }

    // -----------------------------------------------------------------------
    // 17. Comic Pages Drawer Mock (KisComicPagesModel)
    // -----------------------------------------------------------------------
    property QtObject comicPagesModel: QtObject {
        property bool drawerOpen: false
        property string readingOrder: "ltr"
        property int currentPage: 0
        property var pages: [
            { label: "P1", active: true,  spread: false, panelCount: 3 },
            { label: "P2", active: false, spread: true,  panelCount: 6 },
            { label: "P3", active: false, spread: false, panelCount: 4 }
        ]

        function relabel() {
            const next = pages.slice()
            for (let i = 0; i < next.length; i++) {
                next[i] = { label: "P" + (i + 1), active: next[i].active,
                            spread: next[i].spread, panelCount: next[i].panelCount }
            }
            pages = next
        }
        function setActive(index) {
            const next = pages.slice()
            for (let i = 0; i < next.length; i++) {
                next[i] = { label: next[i].label, active: i === index,
                            spread: next[i].spread, panelCount: next[i].panelCount }
            }
            pages = next
        }
        function addPage() {
            const insertPos = Math.max(0, Math.min(currentPage + 1, pages.length))
            const next = pages.slice()
            next.splice(insertPos, 0, { label: "", active: false, spread: false, panelCount: 1 })
            pages = next
            relabel()
            setActive(insertPos)
            currentPage = insertPos
            mock.notify("Page added")
        }
        function duplicateCurrentPage() {
            if (currentPage < 0 || currentPage >= pages.length) return
            const src = pages[currentPage]
            const insertPos = currentPage + 1
            const next = pages.slice()
            next.splice(insertPos, 0, { label: "", active: false, spread: false, panelCount: src.panelCount })
            pages = next
            relabel()
            setActive(insertPos)
            currentPage = insertPos
            mock.notify("Page duplicated")
        }
        function deleteCurrentPage() {
            if (pages.length <= 1 || currentPage < 0 || currentPage >= pages.length) return
            const next = pages.slice()
            next.splice(currentPage, 1)
            pages = next
            relabel()
            currentPage = Math.max(0, Math.min(currentPage, next.length - 1))
            setActive(currentPage)
            mock.notify("Page deleted")
        }
        function movePage(from, to) {
            if (from < 0 || from >= pages.length || to < 0 || to >= pages.length || from === to) return
            const next = pages.slice()
            const moved = next.splice(from, 1)[0]
            next.splice(to, 0, moved)
            pages = next
            relabel()
            if (currentPage === from) currentPage = to
            mock.notify("Page moved")
        }
        function selectPage(index) {
            if (index < 0 || index >= pages.length) return
            setActive(index)
            currentPage = index
            mock.notify("Selected " + pages[index].label)
        }
        function toggleReadingOrder() {
            readingOrder = readingOrder === "ltr" ? "rtl" : "ltr"
            mock.notify("Reading order: " + readingOrder.toUpperCase())
        }
        function dismiss() { drawerOpen = false }
    }

    // -----------------------------------------------------------------------
    // 18. Comic Dialogue Drawer Mock (KisComicDialogueModel)
    // -----------------------------------------------------------------------
    property QtObject comicDialogueModel: QtObject {
        property bool drawerOpen: false
        property string viewMode: "page"
        property string readingOrder: "ltr"
        property int fontSize: 16
        property var entries: [
            { number: 1, kind: "Speech",    text: "Almost at the ridge line!",     page: 1 },
            { number: 2, kind: "Narration", text: "Two hours earlier...",            page: 1 },
            { number: 3, kind: "Shout",     text: "LOOK OUT!",                       page: 2 }
        ]

        function renumber() {
            const next = entries.slice()
            for (let i = 0; i < next.length; i++) {
                next[i] = { number: i + 1, kind: next[i].kind, text: next[i].text, page: next[i].page }
            }
            entries = next
        }
        function addBalloon(kind) {
            const known = ["Speech", "Shout", "Caption", "SFX"]
            let normalized = kind ? (kind.charAt(0).toUpperCase() + kind.slice(1)) : "Speech"
            if (normalized === "Dialogue") normalized = "Speech"
            if (known.indexOf(normalized) === -1) normalized = "Speech"
            const next = entries.slice()
            next.push({ number: next.length + 1, kind: normalized, text: "",
                        page: Math.max(1, Math.floor(next.length / 3) + 1) })
            entries = next
            mock.notify("Added " + normalized + " balloon")
        }
        function removeEntry(index) {
            if (index < 0 || index >= entries.length) return
            const next = entries.slice()
            next.splice(index, 1)
            entries = next
            renumber()
            mock.notify("Dialogue removed")
        }
        function setEntryText(index, text) {
            if (index < 0 || index >= entries.length) return
            const next = entries.slice()
            next[index] = { number: next[index].number, kind: next[index].kind,
                            text: text, page: next[index].page }
            entries = next
            mock.notify("Dialogue updated")
        }
        function stepFontSize(delta) {
            const size = Math.max(8, Math.min(72, fontSize + delta))
            if (size !== fontSize) {
                fontSize = size
                mock.notify("Font size: " + fontSize)
            }
        }
        function toggleReadingOrder() {
            readingOrder = readingOrder === "ltr" ? "rtl" : "ltr"
            mock.notify("Sort order: " + readingOrder.toUpperCase())
        }
        function dismiss() { drawerOpen = false }
    }

    // -----------------------------------------------------------------------
    // 19. Perspective Popover Mock (KisPerspectiveFacade)
    // -----------------------------------------------------------------------
    property QtObject perspectiveFacade: QtObject {
        property bool popoverOpen: false
        property bool guidesVisible: false
        property bool snapEnabled: false
        property string preset: "2pt"
        readonly property var presets: ["1pt", "2pt", "3pt", "isometric", "fisheye"]

        function setPreset(presetId) {
            if (presets.indexOf(presetId) === -1 || preset === presetId) return
            preset = presetId
            mock.notify("Perspective: " + presetId)
        }
        function resetGuides() {
            guidesVisible = false
            snapEnabled = false
            preset = "2pt"
            mock.notify("Guides reset")
        }
        function dismiss() { popoverOpen = false }
    }
}
