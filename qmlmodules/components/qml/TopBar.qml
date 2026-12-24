/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Floating translucent TopBar for v2.0.0 3-Mode Studio (Tablet / Expanded mode).
 * Figma 02_Tablet / TopBar (node 1:283): 1148x46 glass bar inset 16px from the
 * shell edges. Left cluster 34x34 icon tiles on a 38dp pitch (4dp gap),
 * centered Mode Switcher Pill (Illustration | Animation | Comic) and right
 * cluster (tools + drawers + 28dp active-color dot).
 * Mode labels are locked to the canonical 3-Mode Studio contract:
 * activeMode 0 = Illustration, 1 = Animation, 2 = Comic. Tabs are sized from
 * their 12px DemiBold labels so longer words never clip; below the dynamic
 * collision breakpoint a compact dropdown pill takes over.
 * Each visual 34x34 button carries a 44x44 hit target (touchTargetMin).
 * Empty gap between clusters passes all events straight through to the canvas.
 *
 * PERFORMANCE DISCIPLINE: never set `layer.enabled: true` on this overlay or its
 * children. The canvas (KisOpenGLCanvas2) is color-managed, and an explicit
 * layer would force an extra offscreen FBO + texture copy per frame on Android
 * GLES3. Spring/tint animations above only touch scale/opacity/color — these are
 * GPU-cheap and need no layer. Keep `layer.enabled: false` (the default).
 */
Item {
    id: root

    property var facade: null
    property var studioModeFacade: null
    property var timelineFacade: null
    property var comicFacade: null
    property var toolOptionsFacade: null
    property var brushModel: null
    property var comicPagesModel: null
    property var comicDialogueModel: null
    property real uiScale: 1.0

    // Apple-style 4/8pt spatial grid mapped onto the existing AnimaTokens
    // scale. AnimaCanvasShell applies the viewport safe margin (spaceLg);
    // inside the 46dp glass bar, 6dp vertical padding keeps 34dp tool tiles
    // concentric with the 16dp outer radius (16 - 6 = 10 = radiusButton).
    readonly property int barTopGap: 0
    readonly property int barInset: AnimaTokens.spaceLg
    readonly property int barPaddingV: 6
    readonly property int clusterMargin: AnimaTokens.spaceSm
    readonly property int visualSize: AnimaTokens.topBarHeight - 2 * root.barPaddingV
    readonly property int buttonPitch: root.visualSize + AnimaTokens.spaceXs
    readonly property int hitSize: AnimaTokens.touchTargetMin
    readonly property int hitOverhang: Math.round((root.hitSize - root.visualSize) / 2)
    // Mode Switcher: 3dp track padding, 2dp gap, 28dp visual tabs sized from
    // their 12px DemiBold labels + 12dp balanced horizontal padding.
    readonly property int modeTrackPadding: 3
    readonly property int modeTabGap: 2
    readonly property int modeVisualHeight: 28
    readonly property int modeTabPaddingH: AnimaTokens.spaceMd
    readonly property int modeContainerHeight: root.modeVisualHeight + 2 * root.modeTrackPadding
    readonly property var modeTabs: [
        { id: 0, label: qsTr("Illustration"), name: qsTr("Illustration Mode") },
        { id: 1, label: qsTr("Animation"),    name: qsTr("Animation Mode") },
        { id: 2, label: qsTr("Comic"),        name: qsTr("Comic Mode") }
    ]
    //! Computed from the actual tab text metrics (modeRow.implicitWidth) so
    //! longer canonical labels never clip inside a fixed pill width.
    readonly property real modePillWidth: modeRow.implicitWidth + 2 * root.modeTrackPadding

    readonly property bool modesEnabled: Boolean(studioModeFacade)
    readonly property int activeMode: studioModeFacade ? studioModeFacade.activeMode : 0
    readonly property string modeLabel: activeMode === 1 ? qsTr("Animation")
                                        : (activeMode === 2 ? qsTr("Comic") : qsTr("Illustration"))
    readonly property int baseLeftSlotCount: 1 + (activeMode === 1 || activeMode === 2 ? 5 : 4)
    readonly property int rightSlotCount: activeMode === 2 ? 7 : 5
    readonly property int baseLeftWidth: root.baseLeftSlotCount * root.buttonPitch - AnimaTokens.spaceXs
    readonly property int rightClusterWidth: root.rightSlotCount * root.buttonPitch - AnimaTokens.spaceXs
    //! Require a real 8dp breathing gap between the centered mode switcher
    //! and both edge clusters; below this width the dropdown pill takes over.
    readonly property int segmentedModeMinWidth: root.modePillWidth
        + 2 * Math.max(root.baseLeftWidth, root.rightClusterWidth)
        + 2 * (root.clusterMargin + AnimaTokens.spaceSm)
        + 2 * root.barInset
    readonly property bool useSegmentedModes: root.modesEnabled
        && width >= root.segmentedModeMinWidth
    readonly property int leftSlotCount: root.baseLeftSlotCount
        + (root.modesEnabled && !root.useSegmentedModes ? 1 : 0)
    readonly property color colorSurfaceChrome: AnimaTokens.glassBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorAccent: AnimaTokens.accentBlue
    //! Accent-derived selection/press tints, computed from AnimaTokens.accentBlue
    //! so no literal hex is introduced (Figma accent/primary-soft = 22%). The raw
    //! translucent-accent values are shared with out-of-scope files, so they
    //! cannot be minted as canonical tokens without failing check-ui-parity.py.
    readonly property color accentTintSoft: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.18)
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)
    readonly property color accentTintStrong: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.27)

    readonly property bool isHidden: facade && facade.canvasOnly
    visible: opacity > 0.01
    opacity: isHidden ? 0.0 : 1.0
    enabled: !isHidden
    Behavior on opacity { NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic } }
    implicitHeight: root.barTopGap + AnimaTokens.topBarHeight
    height: implicitHeight
    layer.enabled: false // see PERFORMANCE DISCIPLINE above - do not enable

    // The 3-mode studio switcher is part of the Figma 02_Tablet TopBar; make
    // sure a facade created with the legacy v2 gate still exposes the pill.
    onStudioModeFacadeChanged: {
        if (studioModeFacade && studioModeFacade.v2ModesEnabled === false) {
            studioModeFacade.v2ModesEnabled = true
        }
    }
    Component.onCompleted: {
        if (studioModeFacade && studioModeFacade.v2ModesEnabled === false) {
            studioModeFacade.v2ModesEnabled = true
        }
    }

    // Floating glass bar: x=16, y=16, w=1148, h=46, radius 16,
    // surface-topbar #1c1c1ed8, chrome shadow #00000052 offset (0,8) r24.
    GlassSurface {
        id: glassBar
        anchors.top: parent.top
        anchors.topMargin: root.barTopGap
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: root.barInset
        anchors.rightMargin: root.barInset
        height: AnimaTokens.topBarHeight
        cornerRadius: AnimaTokens.radiusGlass
        surfaceColor: root.colorSurfaceChrome
    }

    // Left cluster: 8dp horizontal bar padding, 34dp visual tiles on a 38dp
    // pitch (4dp gap). Each 44x44 hit target centers its tile; centers stay
    // on 0/38/76/114/152.
    Item {
        id: leftCluster
        anchors.left: glassBar.left
        anchors.leftMargin: root.clusterMargin
        anchors.verticalCenter: glassBar.verticalCenter
        height: root.visualSize
        readonly property real maxClusterWidth: root.useSegmentedModes
            ? (glassBar.width - root.modePillWidth) / 2 - root.clusterMargin - AnimaTokens.spaceSm
            : glassBar.width - root.rightClusterWidth - root.clusterMargin * 2 - AnimaTokens.spaceSm
        // Use the actual row width (minus the symmetric hit-box overhang) so
        // the narrow dropdown pill is never truncated by a slot-count guess.
        width: Math.max(0, Math.min(Math.max(0, leftRow.implicitWidth - 2 * root.hitOverhang),
                                    maxClusterWidth))

        Flickable {
            anchors.fill: parent
            anchors.leftMargin: -root.hitOverhang
            anchors.rightMargin: -root.hitOverhang
            anchors.topMargin: -root.hitOverhang
            anchors.bottomMargin: -root.hitOverhang
            contentWidth: leftRow.implicitWidth
            contentHeight: height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Row {
                id: leftRow
                height: parent.height
                spacing: root.buttonPitch - root.hitSize

                // Gallery (Figma Btn/Gallery at cluster x=0)
                Button {
                    id: galleryButton
                    implicitWidth: root.hitSize
                    implicitHeight: root.hitSize
                    hoverEnabled: true
                    scale: pressed ? AnimaTokens.motionPressScale : 1.0
                    Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                    Accessible.name: qsTr("Gallery")
                    onClicked: if (root.facade) root.facade.requestGallery()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: root.visualSize
                            height: root.visualSize
                            radius: AnimaTokens.radiusButton
                            color: galleryButton.pressed ? root.accentTint
                                 : galleryButton.hovered ? AnimaTokens.controlFill
                                 : "transparent"
                        }
                    }
                    contentItem: Item {
                        AnimaIcon {
                            anchors.centerIn: parent
                            iconName: "gallery"
                            size: AnimaTokens.iconSize
                            fallbackText: qsTr("⌂")
                            fallbackPixelSize: 15
                            fallbackFontWeight: Font.Normal
                            color: root.colorTextPrimary
                        }
                    }
                }

                // Compact Mode Switcher dropdown pill (narrow-tablet fallback only).
                Button {
                    id: modePill
                    visible: root.modesEnabled && !root.useSegmentedModes
                    implicitHeight: root.hitSize
                    implicitWidth: Math.max(64, modeLbl.implicitWidth + 20)
                    scale: pressed ? AnimaTokens.motionPressScale : 1.0
                    Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                    Accessible.name: qsTr("Switch Studio Mode")
                    onClicked: modeMenu.open()
                    background: Rectangle {
                        radius: 22
                        color: parent.pressed ? root.accentTintStrong : root.accentTintSoft
                        border.width: 1
                        border.color: root.colorAccent
                    }
                    contentItem: Label {
                        id: modeLbl
                        text: root.modeLabel + " ▾"
                        color: root.colorTextPrimary
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Popup {
                        id: modeMenu
                        y: parent.height + 6
                        width: 176
                        padding: 6
                        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

                        enter: Transition {
                            ParallelAnimation {
                                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutQuint }
                                NumberAnimation { property: "scale"; from: 0.94; to: 1.0; duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutQuint }
                            }
                        }
                        exit: Transition {
                            ParallelAnimation {
                                NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.InCubic }
                                NumberAnimation { property: "scale"; from: 1.0; to: 0.94; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.InCubic }
                            }
                        }

                        background: GlassSurface { radius: 14 }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 4

                            Repeater {
                                model: [
                                    { id: 0, label: qsTr("Illustration") },
                                    { id: 1, label: qsTr("Animation") },
                                    { id: 2, label: qsTr("Comic") }
                                ]
                                delegate: Button {
                                    Layout.fillWidth: true
                                    implicitHeight: 44
                                    readonly property bool isCurr: root.activeMode === modelData.id
                                    onClicked: {
                                        if (root.studioModeFacade) {
                                            root.studioModeFacade.activeMode = modelData.id
                                        }
                                        modeMenu.close()
                                    }
                                    background: Rectangle {
                                        radius: 10
                                        color: parent.isCurr ? root.accentTint : "transparent"
                                    }
                                    contentItem: Label {
                                        text: modelData.label
                                        color: parent.isCurr ? root.colorAccent : root.colorTextPrimary
                                        font.pixelSize: 13
                                        font.weight: parent.isCurr ? Font.DemiBold : Font.Normal
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: 10
                                    }
                                }
                            }
                        }
                    }
                }

                // Mode-aware middle-left actions (Figma Draw: Actions, Adjustments,
                // Selection, Transform — 4 icon buttons after Gallery).
                Repeater {
                    model: root.activeMode === 1
                           ? [
                               { id: "actions",     label: qsTr("Actions"), shortLbl: qsTr("Act"), icon: "actions" },
                               { id: "onion",       label: qsTr("Onion"),   shortLbl: qsTr("Onn"), icon: "onion-skin" },
                               { id: "tool_opts",   label: qsTr("Options"), shortLbl: qsTr("Opt"), icon: "tool-options" },
                               { id: "selection",   label: qsTr("Select"),  shortLbl: qsTr("Sel"), icon: "select" },
                               { id: "transform",   label: qsTr("Xform"),   shortLbl: qsTr("Xfm"), icon: "transform" }
                             ]
                           : (root.activeMode === 2
                              ? [
                                  { id: "actions",   label: qsTr("Actions"), shortLbl: qsTr("Act"), icon: "actions" },
                                  { id: "panels",    label: qsTr("Panels"),  shortLbl: qsTr("Pnl"), icon: "panel-cut" },
                                  { id: "tool_opts", label: qsTr("Options"), shortLbl: qsTr("Opt"), icon: "tool-options" },
                                  { id: "selection", label: qsTr("Select"),  shortLbl: qsTr("Sel"), icon: "select" },
                                  { id: "transform", label: qsTr("Xform"),   shortLbl: qsTr("Xfm"), icon: "transform" }
                                ]
                              : [
                                  { id: "actions",     label: qsTr("Actions"), shortLbl: qsTr("Act"), icon: "actions" },
                                  { id: "adjustments", label: qsTr("Adjust"),  shortLbl: qsTr("Adj"), icon: "adjustments" },
                                  { id: "selection",   label: qsTr("Select"),  shortLbl: qsTr("Sel"), icon: "select" },
                                  { id: "transform",   label: qsTr("Xform"),   shortLbl: qsTr("Xfm"), icon: "transform" }
                                ])
                    delegate: Button {
                        id: actBtn
                        readonly property bool isActive:
                            (modelData.id === "panels" && Boolean(root.comicFacade && root.comicFacade.activeComicTool === "panel_cut"))
                            || (modelData.id === "onion" && Boolean(root.timelineFacade && root.timelineFacade.onionSkinOpen))
                            || (modelData.id === "tool_opts" && Boolean(root.toolOptionsFacade && root.toolOptionsFacade.popoverOpen))
                        implicitWidth: root.hitSize
                        implicitHeight: root.hitSize
                        hoverEnabled: true
                        scale: pressed ? AnimaTokens.motionPressScale : 1.0
                        Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                        Accessible.name: modelData.label
                        onClicked: {
                            if (modelData.id === "actions" && root.facade) root.facade.toggleActions()
                            else if (modelData.id === "adjustments" && root.facade) root.facade.toggleAdjustments()
                            else if (modelData.id === "onion" && root.timelineFacade) root.timelineFacade.toggleOnionSkinPopover()
                            else if (modelData.id === "panels" && root.comicFacade) root.comicFacade.selectTool("panel_cut")
                            else if (modelData.id === "tool_opts" && root.toolOptionsFacade) root.toolOptionsFacade.popoverOpen = !root.toolOptionsFacade.popoverOpen
                            else if (modelData.id === "selection" && root.facade) root.facade.toggleSelection()
                            else if (modelData.id === "transform" && root.facade) root.facade.toggleTransform()
                        }
                        background: Item {
                            Rectangle {
                                anchors.centerIn: parent
                                width: root.visualSize
                                height: root.visualSize
                                radius: AnimaTokens.radiusButton
                                color: actBtn.isActive ? root.colorAccent
                                     : actBtn.pressed ? root.accentTintStrong
                                     : actBtn.hovered ? AnimaTokens.controlFill
                                     : "transparent"
                            }
                        }
                        contentItem: Item {
                            AnimaIcon {
                                anchors.centerIn: parent
                                iconName: modelData.icon
                                size: AnimaTokens.iconSize
                                fallbackText: modelData.shortLbl
                                fallbackPixelSize: 11
                                fallbackFontWeight: Font.Medium
                                color: root.colorTextPrimary
                                // Active-tool tint cross-fades smoothly (110ms token).
                                Behavior on color {
                                    ColorAnimation { duration: AnimaTokens.motionButtonMs; easing.type: Easing.OutCubic }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    // Frosted-glass Mode Switcher Pill: centered container with 3dp track
    // padding, 2dp gap and 28dp visual tabs sized dynamically from their 12px
    // DemiBold labels + 12dp horizontal padding. Each tab keeps a >= 44dp hit
    // box while the visible pill is 28dp tall; inactive tabs are transparent
    // at rest (no nested pill outlines), only the active tab glows accentBlue.
    Item {
        id: modeSwitcher
        visible: root.useSegmentedModes
        anchors.horizontalCenter: glassBar.horizontalCenter
        anchors.verticalCenter: glassBar.verticalCenter
        width: root.modePillWidth
        height: root.modeContainerHeight

        // Container pill: 3dp padding top/bottom around the 28dp visual tabs.
        Rectangle {
            anchors.fill: parent
            radius: AnimaTokens.radiusPill
            color: AnimaTokens.controlFill
        }

        Row {
            id: modeRow
            anchors.centerIn: parent
            height: root.hitSize
            spacing: root.modeTabGap

            Repeater {
                model: root.modeTabs
                delegate: PillButton {
                    id: tabBtn
                    text: modelData.label
                    compact: true
                    leftPadding: 0
                    rightPadding: 0
                    active: root.activeMode === modelData.id
                    implicitWidth: Math.max(root.hitSize,
                                            tabLbl.implicitWidth + 2 * root.modeTabPaddingH)
                    implicitHeight: root.hitSize
                    Accessible.name: modelData.name
                    onClicked: {
                        if (root.studioModeFacade) {
                            root.studioModeFacade.activeMode = modelData.id
                        }
                    }
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: tabBtn.width
                            height: root.modeVisualHeight
                            radius: AnimaTokens.radiusPill
                            color: tabBtn.active ? root.colorAccent
                                 : tabBtn.pressed ? AnimaTokens.controlFillStrong
                                 : tabBtn.hovered ? AnimaTokens.controlFill
                                 : "transparent"
                            border.width: 0
                            border.color: "transparent"
                        }
                    }
                    contentItem: Item {
                        implicitWidth: tabLbl.implicitWidth
                        implicitHeight: tabLbl.implicitHeight
                        Text {
                            id: tabLbl
                            anchors.centerIn: parent
                            text: tabBtn.text
                            color: tabBtn.active ? root.colorTextPrimary : AnimaTokens.textSecondary
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                    }
                }
            }
        }
    }

    // Right cluster: 8dp horizontal bar padding, 34dp visual tiles on a 38dp
    // pitch (4dp gap), plus the 28dp Color Dot centered in its tile.
    Item {
        id: rightCluster
        anchors.right: glassBar.right
        anchors.rightMargin: root.clusterMargin
        anchors.verticalCenter: glassBar.verticalCenter
        height: root.visualSize
        width: root.rightClusterWidth

        Row {
            anchors.centerIn: parent
            spacing: root.buttonPitch - root.hitSize

            Repeater {
                model: root.activeMode === 1
                       ? [
                           { id: "brush",   text: qsTr("B"),  name: qsTr("Brush"),        icon: "brush",         isAction: false },
                           { id: "eraser",  text: qsTr("E"),  name: qsTr("Eraser"),       icon: "eraser",        isAction: false },
                           { id: "add_key", text: qsTr("+K"), name: qsTr("Add Keyframe"), icon: "keyframe-add",  isAction: true }
                         ]
                       : (root.activeMode === 2
                          ? [
                              { id: "brush",   text: qsTr("I"), name: qsTr("Ink Brush"),       icon: "brush",         isAction: false },
                              { id: "fill",    text: qsTr("F"), name: qsTr("Fill / Colorize"), icon: "colorize-mask", isAction: true },
                              { id: "balloon", text: qsTr("T"), name: qsTr("Text / Balloon"),  icon: "balloon",       isAction: false }
                            ]
                          : [
                              { id: "brush",  text: qsTr("B"), name: qsTr("Brush"),  icon: "brush",  isAction: false },
                              { id: "smudge", text: qsTr("S"), name: qsTr("Smudge"), icon: "smudge", isAction: false },
                              { id: "eraser", text: qsTr("E"), name: qsTr("Eraser"), icon: "eraser", isAction: false }
                            ])
                delegate: Button {
                    id: toolBtn
                    readonly property bool active: modelData.isAction
                        ? false
                        : (modelData.id === "balloon"
                           ? Boolean(root.comicFacade && root.comicFacade.activeComicTool === "text_balloon")
                           : Boolean(root.facade && root.facade.activeTool === modelData.id))
                    implicitWidth: root.hitSize
                    implicitHeight: root.hitSize
                    hoverEnabled: true
                    scale: pressed ? AnimaTokens.motionPressScale : 1.0
                    Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: modelData.id === "brush" ? qsTr("%1 (B)").arg(modelData.name)
                                : (modelData.id === "smudge" ? qsTr("%1 (S)").arg(modelData.name)
                                : (modelData.id === "eraser" ? qsTr("%1 (E)").arg(modelData.name)
                                : modelData.name))
                    Accessible.name: modelData.name
                    onClicked: {
                        if (modelData.id === "add_key" && root.timelineFacade) {
                            root.timelineFacade.addBlankFrame()
                        } else if (modelData.id === "fill" && root.comicFacade) {
                            root.comicFacade.updateColorizeMask()
                        } else if (modelData.id === "balloon" && root.comicFacade) {
                            root.comicFacade.selectTool("text_balloon")
                        } else if (root.facade) {
                            root.facade.activateTool(modelData.id)
                        }
                    }
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: root.visualSize
                            height: root.visualSize
                            radius: AnimaTokens.radiusButton
                            color: toolBtn.active ? root.colorAccent
                                 : toolBtn.pressed ? root.accentTintStrong
                                 : (modelData.isAction || toolBtn.hovered) ? AnimaTokens.controlFill
                                 : "transparent"
                            border.width: modelData.isAction && !toolBtn.active ? 1 : 0
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        AnimaIcon {
                            anchors.centerIn: parent
                            iconName: modelData.icon
                            size: AnimaTokens.iconSize
                            fallbackText: modelData.text
                            fallbackPixelSize: modelData.text.length > 1 ? 11 : 14
                            fallbackFontWeight: Font.Medium
                            color: root.colorTextPrimary
                        }
                    }
                }
            }

            // Layers (Figma Btn/Layers at cluster x=120)
            Button {
                id: layersButton
                implicitWidth: root.hitSize
                implicitHeight: root.hitSize
                hoverEnabled: true
                scale: pressed ? AnimaTokens.motionPressScale : 1.0
                Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                ToolTip.visible: hovered
                ToolTip.delay: 400
                ToolTip.text: qsTr("Layers")
                Accessible.name: qsTr("Layers")
                onClicked: if (root.facade) root.facade.toggleLayers()
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: root.visualSize
                        height: root.visualSize
                        radius: AnimaTokens.radiusButton
                        color: layersButton.pressed ? root.accentTintStrong
                             : layersButton.hovered ? AnimaTokens.controlFill
                             : "transparent"
                    }
                }
                contentItem: Item {
                    AnimaIcon {
                        anchors.centerIn: parent
                        iconName: "layers"
                        size: AnimaTokens.iconSize
                        fallbackText: qsTr("L")
                        fallbackPixelSize: 15
                        fallbackFontWeight: Font.Medium
                        color: root.colorTextPrimary
                    }
                }
            }

            // Comic Mode drawer triggers (Batch 16)
            Button {
                id: comicPagesButton
                visible: root.activeMode === 2
                implicitWidth: root.hitSize
                implicitHeight: root.hitSize
                hoverEnabled: true
                scale: pressed ? AnimaTokens.motionPressScale : 1.0
                Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                ToolTip.visible: hovered
                ToolTip.delay: 400
                ToolTip.text: qsTr("Pages")
                Accessible.name: qsTr("Pages")
                onClicked: if (root.comicPagesModel) root.comicPagesModel.drawerOpen = !root.comicPagesModel.drawerOpen
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: root.visualSize
                        height: root.visualSize
                        radius: AnimaTokens.radiusButton
                        color: root.comicPagesModel && root.comicPagesModel.drawerOpen
                               ? root.accentTint
                               : (comicPagesButton.pressed ? root.accentTintStrong
                                  : comicPagesButton.hovered ? AnimaTokens.controlFill : "transparent")
                    }
                }
                contentItem: Item {
                    AnimaIcon {
                        anchors.centerIn: parent
                        iconName: "gallery"
                        size: AnimaTokens.iconSize
                        fallbackText: qsTr("P")
                        fallbackPixelSize: 15
                        fallbackFontWeight: Font.Medium
                        color: root.colorTextPrimary
                    }
                }
            }

            Button {
                id: comicDialogueButton
                visible: root.activeMode === 2
                implicitWidth: root.hitSize
                implicitHeight: root.hitSize
                hoverEnabled: true
                scale: pressed ? AnimaTokens.motionPressScale : 1.0
                Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                ToolTip.visible: hovered
                ToolTip.delay: 400
                ToolTip.text: qsTr("Dialogue")
                Accessible.name: qsTr("Dialogue")
                onClicked: if (root.comicDialogueModel) root.comicDialogueModel.drawerOpen = !root.comicDialogueModel.drawerOpen
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: root.visualSize
                        height: root.visualSize
                        radius: AnimaTokens.radiusButton
                        color: root.comicDialogueModel && root.comicDialogueModel.drawerOpen
                               ? root.accentTint
                               : (comicDialogueButton.pressed ? root.accentTintStrong
                                  : comicDialogueButton.hovered ? AnimaTokens.controlFill : "transparent")
                    }
                }
                contentItem: Item {
                    AnimaIcon {
                        anchors.centerIn: parent
                        iconName: "balloon"
                        size: AnimaTokens.iconSize
                        fallbackText: qsTr("D")
                        fallbackPixelSize: 15
                        fallbackFontWeight: Font.Medium
                        color: root.colorTextPrimary
                    }
                }
            }

            // Active Color Dot (Figma Color Dot Slot at cluster x=160: 28dp dot
            // centered in the 36dp visual slot).
            Button {
                id: colorButton
                implicitWidth: root.hitSize
                implicitHeight: root.hitSize
                hoverEnabled: true
                scale: pressed ? AnimaTokens.motionPressScale : 1.0
                Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                ToolTip.visible: hovered
                ToolTip.delay: 400
                ToolTip.text: qsTr("Active Color")
                Accessible.name: qsTr("Active Color")
                onClicked: if (root.facade) root.facade.toggleColor()
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: root.visualSize
                        height: root.visualSize
                        radius: AnimaTokens.radiusButton
                        color: colorButton.pressed ? root.accentTintStrong
                             : colorButton.hovered ? AnimaTokens.controlFill
                             : "transparent"
                    }
                }
                contentItem: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: 28
                        height: 28
                        radius: 14
                        color: root.facade ? root.facade.activeColor : root.colorAccent
                        border.width: 2
                        border.color: AnimaTokens.textPrimary
                    }
                }
            }
        }
    }
}
