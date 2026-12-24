/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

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

    // Responsive breakpoints (< 600dp = Phone, >= 1280dp = Desktop Wide)
    readonly property bool isCompact: width < 600
    readonly property bool isDesktopWide: width >= 1280
    readonly property bool panelsPinned: isDesktopWide && Boolean(actionsFacade && actionsFacade.pinDesktopPanels)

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
    property var setupWizardFacade: null
    property var comicPagesModel: null
    property var comicDialogueModel: null
    property var perspectiveFacade: null

    // Persistent UI Scale (0.75..1.50, default 1.0)
    readonly property real uiScale: actionsFacade ? actionsFacade.uiScale : 1.0

    // Accent overlay states (TopBar/RadialQuickMenu convention; Figma --accent-primary-soft family)
    readonly property color accentTint: Qt.rgba(AnimaTokens.accentBlue.r, AnimaTokens.accentBlue.g, AnimaTokens.accentBlue.b, 0.22)
    readonly property color accentTintStrong: Qt.rgba(AnimaTokens.accentBlue.r, AnimaTokens.accentBlue.g, AnimaTokens.accentBlue.b, 0.27)

    // Active bottom mode dock height calculation for collision-free contextual bar positioning.
    // Figma 06_Animation_Timeline AnimationTimelineBar (4:283) = 129dp tall on tablet;
    // Figma 03_Phone PhoneBottomBar (1:557) = 56dp tall, bottom inset 30dp (y=758 of 844).
    readonly property int phoneBottomMargin: 30
    readonly property int phoneSideMargin: AnimaTokens.spaceLg
    readonly property int phoneTopMargin: 52
    readonly property int phoneTopBarHeight: Math.max(46, Math.round(46 * root.uiScale))

    readonly property int activeModeDockHeight: {
        if (root.topBarFacade && root.topBarFacade.canvasOnly) return 0
        if (!root.studioModeFacade || !root.studioModeFacade.v2ModesEnabled) return 0
        if (root.studioModeFacade.activeMode === 1) {
            const collapsed = root.timelineFacade ? root.timelineFacade.collapsed : false
            const base = collapsed ? 58 : (root.isCompact ? 136 : 129)
            return Math.max(collapsed ? 52 : 120, Math.round(base * root.uiScale))
        }
        if (root.studioModeFacade.activeMode === 2) {
            return Math.max(45, Math.round(45 * root.uiScale))
        }
        return 0
    }

    readonly property int contextualBottomMargin: {
        if (root.isCompact) {
            const phoneBarHeight = (root.topBarFacade && root.topBarFacade.canvasOnly)
                ? 0
                : (Math.max(56, Math.round(56 * root.uiScale)) + root.phoneBottomMargin)
            const dockHeight = root.activeModeDockHeight > 0 ? (root.activeModeDockHeight + AnimaTokens.spaceMd) : 0
            return phoneBarHeight + dockHeight + AnimaTokens.spaceMd
        }
        if (root.activeModeDockHeight > 0) {
            return root.activeModeDockHeight + AnimaTokens.spaceMd + AnimaTokens.spaceLg
        }
        return AnimaTokens.spaceLg
    }

    readonly property int topChromeClearance: {
        if (root.topBarFacade && root.topBarFacade.canvasOnly) return AnimaTokens.spaceLg
        if (root.isCompact) {
            // Figma 03_Phone PhoneTopBar (1:532) sits at y=52, height 46.
            return root.phoneTopMargin + root.phoneTopBarHeight + AnimaTokens.spaceMd
        }
        // Viewport safe margin (16) + TopBar height (46) + popover gap (12).
        return AnimaTokens.spaceLg + AnimaTokens.topBarHeight + AnimaTokens.spaceMd
    }

    // Color-Drop state forwarded from top bar drag gesture
    property alias colorDropActive: colorDropOverlay.active
    property alias colorDropThreshold: colorDropOverlay.threshold

    // Convenience helper to trigger a transient feedback pill
    function showToast(message) {
        statusToast.showToast(message)
    }

    // Convenience helper to dismiss all unpinned transient popovers on stylus canvas touch
    function dismissAllPopovers() {
        if (layersModel && !root.panelsPinned) layersModel.dismissOnCanvasTouch()
        if (actionsFacade) actionsFacade.dismiss()
        if (adjustmentsFacade) adjustmentsFacade.dismiss()
        if (toolOptionsFacade) toolOptionsFacade.dismiss()
        if (brushModel && !root.panelsPinned) brushModel.dismissOnCanvasTouch()
        if (colorFacade) colorFacade.dismissOnCanvasTouch()
        if (radialMenuFacade) radialMenuFacade.dismiss()
        if (timelineFacade) timelineFacade.onionSkinOpen = false
        if (comicPagesModel) comicPagesModel.dismiss()
        if (comicDialogueModel) comicDialogueModel.dismiss()
        if (perspectiveFacade) perspectiveFacade.dismiss()
    }

    // Desktop keyboard shortcuts (works on desktop Qt 6 and qml6 preview)
    DesktopShortcuts {
        topBarFacade: root.topBarFacade
        thumbSidebarFacade: root.thumbSidebarFacade
        studioModeFacade: root.studioModeFacade
        timelineFacade: root.timelineFacade
        actionsFacade: root.actionsFacade
        shortcutsEnabled: !root.isCompact
    }

    // Mutual exclusion between SelectionBar and TransformBar
    Connections {
        target: root.selectionFacade
        function onActiveChanged() {
            if (root.selectionFacade && root.selectionFacade.active && root.transformFacade && root.transformFacade.active) {
                root.transformFacade.active = false
            }
        }
    }
    Connections {
        target: root.transformFacade
        function onActiveChanged() {
            if (root.transformFacade && root.transformFacade.active && root.selectionFacade && root.selectionFacade.active) {
                root.selectionFacade.active = false
            }
        }
    }

    // Clear transient popovers and Onion Skin popup whenever StudioMode changes
    Connections {
        target: root.studioModeFacade
        function onActiveModeChanged() {
            root.dismissAllPopovers()
        }
    }

    // Mutual exclusion for the right-edge drawers: Layers, ComicPages, and
    // ComicDialogue each close the other two when opened (Batch 16).
    Connections {
        target: root.layersModel
        function onDrawerOpenChanged() {
            if (root.layersModel && root.layersModel.drawerOpen) {
                if (root.comicPagesModel) root.comicPagesModel.drawerOpen = false
                if (root.comicDialogueModel) root.comicDialogueModel.drawerOpen = false
            }
        }
    }
    Connections {
        target: root.comicPagesModel
        function onDrawerOpenChanged() {
            if (root.comicPagesModel && root.comicPagesModel.drawerOpen) {
                if (root.layersModel && !root.panelsPinned) root.layersModel.drawerOpen = false
                if (root.comicDialogueModel) root.comicDialogueModel.drawerOpen = false
            }
        }
    }
    Connections {
        target: root.comicDialogueModel
        function onDrawerOpenChanged() {
            if (root.comicDialogueModel && root.comicDialogueModel.drawerOpen) {
                if (root.layersModel && !root.panelsPinned) root.layersModel.drawerOpen = false
                if (root.comicPagesModel) root.comicPagesModel.drawerOpen = false
            }
        }
    }

    // Floating TopBar (expanded tablet/desktop mode).
    // Unified viewport safe margin: x=16, y=16, 1148x46 (spaceLg on all edges).
    TopBar {
        id: topBar
        visible: !root.isCompact && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: AnimaTokens.spaceLg
        facade: root.topBarFacade
        studioModeFacade: root.studioModeFacade
        timelineFacade: root.timelineFacade
        comicFacade: root.comicFacade
        toolOptionsFacade: root.toolOptionsFacade
        brushModel: root.brushModel
        comicPagesModel: root.comicPagesModel
        comicDialogueModel: root.comicDialogueModel
        uiScale: root.uiScale
    }

    // Compact Phone Top Bar (< 600dp).
    // Figma 03_Phone_390x844 / PhoneTopBar (1:532): 358x46 glass bar at (16,52)
    // with Gallery (44x40 @9,3), centered History Undo/Redo pair (92x40 @133,3),
    // and More/Actions (44x40 @305,3). Mode switch, Tool Options, and Brush
    // Library stay reachable through the More > Actions sheet.
    Item {
        id: phoneTopMicroBar
        readonly property bool barShown: root.isCompact && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        visible: opacity > 0.01
        opacity: barShown ? 1.0 : 0.0
        enabled: barShown
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: root.phoneTopMargin
        anchors.leftMargin: root.phoneSideMargin
        anchors.rightMargin: root.phoneSideMargin
        height: root.phoneTopBarHeight
        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        GlassSurface {
            anchors.fill: parent
            cornerRadius: AnimaTokens.radiusCard
            surfaceColor: AnimaTokens.glassBg
        }

        // Gallery
        Button {
            id: phoneGalleryBtn
            anchors.left: parent.left
            anchors.leftMargin: 9
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 44
            implicitHeight: 44
            hoverEnabled: true
            Accessible.name: qsTr("Gallery")
            onClicked: if (root.topBarFacade) root.topBarFacade.requestGallery()
            background: Item {
                Rectangle {
                    anchors.centerIn: parent
                    width: 44
                    height: 40
                    radius: AnimaTokens.radiusButton
                    color: phoneGalleryBtn.pressed ? AnimaTokens.controlFillStrong
                         : phoneGalleryBtn.hovered ? AnimaTokens.controlFill
                         : "transparent"
                }
            }
            contentItem: Item {
                AnimaIcon {
                    anchors.centerIn: parent
                    iconName: "gallery"
                    size: AnimaTokens.iconSize
                    fallbackText: qsTr("⌂")
                    fallbackPixelSize: 16
                    color: AnimaTokens.textPrimary
                }
            }
        }

        // History: Undo + Redo (Figma 92x40 centered at x=133)
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Button {
                id: phoneUndoBtn
                implicitWidth: 44
                implicitHeight: 44
                enabled: root.thumbSidebarFacade ? root.thumbSidebarFacade.canUndo : false
                hoverEnabled: true
                Accessible.name: qsTr("Undo")
                onClicked: if (root.thumbSidebarFacade) root.thumbSidebarFacade.undo()
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: 44
                        height: 40
                        radius: AnimaTokens.radiusButton
                        color: phoneUndoBtn.pressed ? AnimaTokens.controlFillStrong
                             : phoneUndoBtn.hovered ? AnimaTokens.controlFill
                             : "transparent"
                    }
                }
                contentItem: Item {
                    AnimaIcon {
                        anchors.centerIn: parent
                        iconName: "undo"
                        size: AnimaTokens.iconSize
                        fallbackText: qsTr("↶")
                        fallbackPixelSize: 16
                        color: phoneUndoBtn.enabled ? AnimaTokens.textPrimary : AnimaTokens.textSecondary
                    }
                }
            }

            Button {
                id: phoneRedoBtn
                implicitWidth: 44
                implicitHeight: 44
                enabled: root.thumbSidebarFacade ? root.thumbSidebarFacade.canRedo : false
                hoverEnabled: true
                Accessible.name: qsTr("Redo")
                onClicked: if (root.thumbSidebarFacade) root.thumbSidebarFacade.redo()
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: 44
                        height: 40
                        radius: AnimaTokens.radiusButton
                        color: phoneRedoBtn.pressed ? AnimaTokens.controlFillStrong
                             : phoneRedoBtn.hovered ? AnimaTokens.controlFill
                             : "transparent"
                    }
                }
                contentItem: Item {
                    AnimaIcon {
                        anchors.centerIn: parent
                        iconName: "redo"
                        size: AnimaTokens.iconSize
                        fallbackText: qsTr("↷")
                        fallbackPixelSize: 16
                        color: phoneRedoBtn.enabled ? AnimaTokens.textPrimary : AnimaTokens.textSecondary
                    }
                }
            }
        }

        // More / Actions (includes Tool Options, Brush Library, Mode switch)
        Button {
            id: phoneMoreBtn
            readonly property bool isOpen: Boolean(root.actionsFacade && root.actionsFacade.popoverOpen)
            anchors.right: parent.right
            anchors.rightMargin: 9
            anchors.verticalCenter: parent.verticalCenter
            implicitWidth: 44
            implicitHeight: 44
            hoverEnabled: true
            Accessible.name: qsTr("More actions")
            onClicked: if (root.topBarFacade) root.topBarFacade.toggleActions()
            background: Item {
                Rectangle {
                    anchors.centerIn: parent
                    width: 44
                    height: 40
                    radius: AnimaTokens.radiusButton
                    color: phoneMoreBtn.isOpen ? root.accentTint
                         : phoneMoreBtn.pressed ? AnimaTokens.controlFillStrong
                         : phoneMoreBtn.hovered ? AnimaTokens.controlFill
                         : "transparent"
                }
            }
            contentItem: Item {
                AnimaIcon {
                    anchors.centerIn: parent
                    iconName: "actions"
                    size: AnimaTokens.iconSize
                    fallbackText: qsTr("⋯")
                    fallbackPixelSize: 16
                    color: phoneMoreBtn.isOpen ? AnimaTokens.accentBlue : AnimaTokens.textPrimary
                }
            }
        }
    }

    // Flippable Edge Thumb Sidebar (expanded tablet/desktop mode)
    ThumbSidebar {
        id: thumbSidebar
        visible: !root.isCompact && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        anchors.fill: parent
        facade: root.thumbSidebarFacade
        timelineFacade: root.timelineFacade
        animationMode: root.studioModeFacade ? (root.studioModeFacade.activeMode === 1) : false
        uiScale: root.uiScale
        // Animation Mode hosts the filmstrip dock at the bottom; raise the
        // capsule to the standard top-chrome clearance (16 + 46 + 12 = 74)
        // so it never collides with the dock at 1180x820 or uiScale 1.5.
        topInset: root.studioModeFacade
                  && root.studioModeFacade.v2ModesEnabled
                  && root.studioModeFacade.activeMode === 1
                  ? (AnimaTokens.spaceLg + AnimaTokens.topBarHeight + AnimaTokens.spaceMd)
                  : 180
    }

    // Compact Phone Bottom Toolbar (< 600dp)
    PhoneBottomBar {
        id: phoneBottomBar
        visible: root.isCompact && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: root.phoneSideMargin
        anchors.rightMargin: root.phoneSideMargin
        anchors.bottomMargin: root.phoneBottomMargin
        topBarFacade: root.topBarFacade
        studioModeFacade: root.studioModeFacade
        timelineFacade: root.timelineFacade
        comicFacade: root.comicFacade
        thumbSidebarFacade: root.thumbSidebarFacade
        brushModel: root.brushModel
        comicPagesModel: root.comicPagesModel
        comicDialogueModel: root.comicDialogueModel
        uiScale: root.uiScale
    }

    // Contextual Selection Bar
    SelectionBar {
        id: selectionBar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.contextualBottomMargin
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        selectionFacade: root.selectionFacade
        uiScale: root.uiScale
    }

    // Contextual Transform Bar
    TransformBar {
        id: transformBar
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.contextualBottomMargin
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        transformFacade: root.transformFacade
        uiScale: root.uiScale
    }

    // Color-Drop Live Threshold Overlay
    ColorDropOverlay {
        id: colorDropOverlay
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: root.topChromeClearance
        uiScale: root.uiScale
    }

    // Transient Gesture Feedback Toast
    StatusToast {
        id: statusToast
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: colorDropOverlay.visible ? (root.topChromeClearance + colorDropOverlay.height + AnimaTokens.spaceSm) : root.topChromeClearance
        uiScale: root.uiScale
    }

    // Transient Popovers & Drawers (auto-dismiss on outside canvas touch)
    LayersDrawer {
        id: layersDrawer
        layersModel: root.layersModel
        uiScale: root.uiScale
        pinned: root.panelsPinned
    }

    ActionsPopover {
        id: actionsPopover
        actionsFacade: root.actionsFacade
        legacyDialogBridge: root.legacyDialogBridge
        toolOptionsFacade: root.toolOptionsFacade
        setupWizardFacade: root.setupWizardFacade
        topBarFacade: root.topBarFacade
        studioModeFacade: root.studioModeFacade
        brushModel: root.brushModel
        uiScale: root.uiScale
    }

    AdjustmentsPopover {
        id: adjustmentsPopover
        adjustmentsFacade: root.adjustmentsFacade
        uiScale: root.uiScale
        contextualBottomMargin: root.contextualBottomMargin
    }

    ToolOptionsPopover {
        id: toolOptionsPopover
        toolOptionsFacade: root.toolOptionsFacade
        perspectiveFacade: root.perspectiveFacade
        uiScale: root.uiScale
    }

    // Right-edge comic drawers (Batch 16), mutually exclusive with LayersDrawer
    // via the Connections blocks above.
    ComicPagesDrawer {
        id: comicPagesDrawer
        comicPagesModel: root.comicPagesModel
        uiScale: root.uiScale
    }

    ComicDialogueDrawer {
        id: comicDialogueDrawer
        comicDialogueModel: root.comicDialogueModel
        uiScale: root.uiScale
    }

    PerspectivePopover {
        id: perspectivePopover
        perspectiveFacade: root.perspectiveFacade
        uiScale: root.uiScale
    }

    // v2.0.0 bottom contextual slot for Animation Mode (Filmstrip Timeline) with smooth transition
    Item {
        id: animationModeSlot
        readonly property bool shown: root.studioModeFacade && root.studioModeFacade.v2ModesEnabled
                                      && root.studioModeFacade.activeMode === 1
                                      && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: root.isCompact ? root.phoneSideMargin : AnimaTokens.spaceLg
        anchors.rightMargin: root.isCompact ? root.phoneSideMargin : AnimaTokens.spaceLg
        anchors.bottomMargin: root.isCompact
            ? (root.phoneBottomMargin + Math.max(56, Math.round(56 * root.uiScale)) + AnimaTokens.spaceMd)
            : AnimaTokens.spaceLg
        height: animLoader.item ? animLoader.item.height : Math.max(120, Math.round((root.isCompact ? 136 : 129) * root.uiScale))
        opacity: shown ? 1.0 : 0.0
        visible: opacity > 0.01
        enabled: shown
        transform: Translate {
            y: animationModeSlot.shown ? 0 : 18
            Behavior on y { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        Loader {
            id: animLoader
            anchors.fill: parent
            active: root.studioModeFacade && root.studioModeFacade.v2ModesEnabled && animationModeSlot.visible
            sourceComponent: Component {
                AnimationTimelineDock {
                    timelineFacade: root.timelineFacade
                    legacyDialogBridge: root.legacyDialogBridge
                    uiScale: root.uiScale
                }
            }
        }
    }

    // v2.0.0 bottom contextual slot for Comic Mode (Contextual Pill) with smooth transition
    Item {
        id: comicModeSlot
        readonly property bool shown: root.studioModeFacade && root.studioModeFacade.v2ModesEnabled
                                      && root.studioModeFacade.activeMode === 2
                                      && !(root.topBarFacade && root.topBarFacade.canvasOnly)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.isCompact
            ? (root.phoneBottomMargin + Math.max(56, Math.round(56 * root.uiScale)) + AnimaTokens.spaceMd)
            : AnimaTokens.spaceLg
        width: comicLoader.item ? comicLoader.item.width : 0
        height: Math.max(45, Math.round(45 * root.uiScale))
        opacity: shown ? 1.0 : 0.0
        visible: opacity > 0.01
        enabled: shown
        transform: Translate {
            y: comicModeSlot.shown ? 0 : 18
            Behavior on y { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
        Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

        Loader {
            id: comicLoader
            anchors.fill: parent
            active: root.studioModeFacade && root.studioModeFacade.v2ModesEnabled && comicModeSlot.visible
            sourceComponent: Component {
                ComicModePill {
                    comicFacade: root.comicFacade
                    perspectiveFacade: root.perspectiveFacade
                    uiScale: root.uiScale
                    maxWidth: root.width - 2 * (root.isCompact ? root.phoneSideMargin : AnimaTokens.spaceLg)
                }
            }
        }
    }

    BrushLibraryPopover {
        id: brushLibraryPopover
        brushModel: root.brushModel
        uiScale: root.uiScale
        pinned: root.panelsPinned
    }

    ColorStudioPopover {
        id: colorStudioPopover
        anchors.fill: parent
        colorFacade: root.colorFacade
        uiScale: root.uiScale
        contextualBottomMargin: Math.max(24, root.contextualBottomMargin)
    }

    // Radial Quick Menu & Finger Eyedropper Loupe
    RadialQuickMenu {
        id: radialQuickMenu
        menuFacade: root.radialMenuFacade
        uiScale: root.uiScale
    }

    EyedropperLoupe {
        id: eyedropperLoupe
        loupeFacade: root.loupeFacade
        uiScale: root.uiScale
    }

    // First-Run Setup Wizard (v2.0.0-beta.1-setup)
    SetupWizard {
        id: setupWizard
        wizardFacade: root.setupWizardFacade
        studioModeFacade: root.studioModeFacade
        actionsFacade: root.actionsFacade
        uiScale: root.uiScale
    }

    // Canvas-only recovery pill: touch users can always leave canvasOnly,
    // even on phones where Tab (DesktopShortcuts) does not exist.
    Button {
        id: canvasOnlyExit
        visible: root.topBarFacade ? root.topBarFacade.canvasOnly : false
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: AnimaTokens.spaceLg
        implicitHeight: Math.max(44, Math.round(44 * root.uiScale))
        leftPadding: 18
        rightPadding: 18
        Accessible.name: qsTr("Exit canvas-only view")
        onClicked: if (root.topBarFacade) root.topBarFacade.canvasOnly = false
        background: FloatingSurface { radius: 22 }
        contentItem: RowLayout {
            spacing: 6
            AnimaIcon {
                iconName: "exit-fullscreen"
                size: AnimaTokens.iconSize
                fallbackText: qsTr("⤢")
                fallbackPixelSize: 14
                color: AnimaTokens.textPrimary
            }
            Label {
                text: qsTr("Exit")
                color: AnimaTokens.textPrimary
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }
        }
        opacity: visible ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutQuint }
        }
    }
}
