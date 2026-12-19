/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick

/**
 * Root QML overlay orchestrator for v1.0.0 Core UI (AnimaCanvasShell).
 * Combines TopBar, ThumbSidebar, PhoneBottomBar, LayersDrawer, SelectionBar,
 * TransformBar, ColorDropOverlay, StatusToast, ActionsPopover,
 * AdjustmentsPopover, BrushLibraryPopover, ColorStudioPopover,
 * RadialQuickMenu, and EyedropperLoupe over a transparent pass-through canvas.
 *
 * Ready to host over KisOpenGLCanvas2 via KisQQuickWidget behind a feature flag.
 */
Item {
    id: root

    // Responsive breakpoint (< 600dp = Phone / Compact, >= 600dp = Tablet / Expanded)
    readonly property bool isCompact: width < 600

    // Inject C++ facades from host container
    property var topBarFacade: null
    property var thumbSidebarFacade: null
    property var layersModel: null
    property var actionsFacade: null
    property var adjustmentsFacade: null
    property var selectionFacade: null
    property var transformFacade: null
    property var brushModel: null
    property var colorFacade: null
    property var radialMenuFacade: null
    property var loupeFacade: null
    property var legacyDialogBridge: null
    property var toolOptionsFacade: null
    property var studioModeFacade: null
    property var timelineFacade: null
    property var comicFacade: null

    // Color-Drop state forwarded from top bar drag gesture
    property alias colorDropActive: colorDropOverlay.active
    property alias colorDropThreshold: colorDropOverlay.threshold

    // Convenience helper to trigger a transient feedback pill
    function showToast(message) {
        statusToast.showToast(message)
    }

    // Convenience helper to dismiss all unpinned transient popovers on stylus canvas touch
    function dismissAllPopovers() {
        if (layersModel) layersModel.dismissOnCanvasTouch()
        if (actionsFacade) actionsFacade.dismiss()
        if (adjustmentsFacade) adjustmentsFacade.dismiss()
        if (toolOptionsFacade) toolOptionsFacade.dismiss()
        if (brushModel) brushModel.dismissOnCanvasTouch()
        if (colorFacade) colorFacade.dismissOnCanvasTouch()
        if (radialMenuFacade) radialMenuFacade.dismiss()
        if (timelineFacade) timelineFacade.onionSkinOpen = false
    }

    // Floating TopBar (expanded tablet/desktop mode)
    TopBar {
        id: topBar
        visible: !root.isCompact && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 8
        facade: root.topBarFacade
        studioModeFacade: root.studioModeFacade
        timelineFacade: root.timelineFacade
        comicFacade: root.comicFacade
    }

    // Flippable Edge Thumb Sidebar (expanded tablet/desktop mode)
    ThumbSidebar {
        id: thumbSidebar
        visible: !root.isCompact && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        anchors.fill: parent
        facade: root.thumbSidebarFacade
        timelineFacade: root.timelineFacade
        animationMode: root.studioModeFacade ? (root.studioModeFacade.activeMode === 1) : false
    }

    // Compact Phone Bottom Toolbar (< 600dp)
    PhoneBottomBar {
        id: phoneBottomBar
        visible: root.isCompact && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 8
        topBarFacade: root.topBarFacade
    }

    // Contextual Selection Bar
    SelectionBar {
        id: selectionBar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.isCompact ? 80 : ((animationModeSlot.active && root.timelineFacade && !root.timelineFacade.collapsed) ? 166 : 18)
        selectionFacade: root.selectionFacade
    }

    // Contextual Transform Bar
    TransformBar {
        id: transformBar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.isCompact ? 80 : ((animationModeSlot.active && root.timelineFacade && !root.timelineFacade.collapsed) ? 166 : 18)
        transformFacade: root.transformFacade
    }

    // Color-Drop Live Threshold Overlay
    ColorDropOverlay {
        id: colorDropOverlay
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: root.isCompact ? 16 : 72
    }

    // Transient Gesture Feedback Toast
    StatusToast {
        id: statusToast
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: colorDropOverlay.visible ? 72 : (root.isCompact ? 16 : 72)
    }

    // Transient Popovers & Drawers (auto-dismiss on outside canvas touch)
    LayersDrawer {
        id: layersDrawer
        layersModel: root.layersModel
    }

    ActionsPopover {
        id: actionsPopover
        actionsFacade: root.actionsFacade
        legacyDialogBridge: root.legacyDialogBridge
    }

    AdjustmentsPopover {
        id: adjustmentsPopover
        adjustmentsFacade: root.adjustmentsFacade
    }

    ToolOptionsPopover {
        id: toolOptionsPopover
        toolOptionsFacade: root.toolOptionsFacade
    }

    // v2.0.0 bottom contextual slot for Animation Mode (Filmstrip Timeline)
    Loader {
        id: animationModeSlot
        active: root.studioModeFacade && root.studioModeFacade.v2ModesEnabled && root.studioModeFacade.activeMode === 1
        visible: active && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 8
        anchors.bottomMargin: root.isCompact ? 80 : 12
        sourceComponent: Component {
            AnimationTimelineDock {
                timelineFacade: root.timelineFacade
                legacyDialogBridge: root.legacyDialogBridge
            }
        }
    }

    // v2.0.0 bottom contextual slot for Comic Mode (Contextual Pill)
    Loader {
        id: comicModeSlot
        active: root.studioModeFacade && root.studioModeFacade.v2ModesEnabled && root.studioModeFacade.activeMode === 2
        visible: active && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.isCompact ? 80 : 12
        sourceComponent: Component {
            ComicModePill {
                comicFacade: root.comicFacade
            }
        }
    }

    BrushLibraryPopover {
        id: brushLibraryPopover
        brushModel: root.brushModel
    }

    ColorStudioPopover {
        id: colorStudioPopover
        anchors.fill: parent
        colorFacade: root.colorFacade
    }

    // Radial Quick Menu & Finger Eyedropper Loupe
    RadialQuickMenu {
        id: radialQuickMenu
        menuFacade: root.radialMenuFacade
    }

    EyedropperLoupe {
        id: eyedropperLoupe
        loupeFacade: root.loupeFacade
    }
}
