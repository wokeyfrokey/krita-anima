/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Floating translucent TopBar for v2.0.0 3-Mode Studio (Tablet / Expanded mode).
 * Includes a frosted-glass Mode Switcher Pill (Illustration | Animation | Comic)
 * next to Gallery and morphs left/right clusters cleanly with zero document reload.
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
    property real uiScale: 1.0

    readonly property bool isNarrowTablet: width < 840
    readonly property int minTouch: Math.max(44, Math.round(48 * uiScale))
    readonly property int activeMode: studioModeFacade ? studioModeFacade.activeMode : 0
    readonly property bool modesEnabled: studioModeFacade ? studioModeFacade.v2ModesEnabled : false
    readonly property string modeLabel: activeMode === 1 ? qsTr("Anim") : (activeMode === 2 ? qsTr("Comic") : qsTr("Draw"))
    readonly property color colorSurfaceChrome: AnimaTokens.glassBg
    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorAccent: AnimaTokens.accentBlue

    readonly property bool isHidden: facade && facade.canvasOnly
    visible: opacity > 0.01
    opacity: isHidden ? 0.0 : 1.0
    enabled: !isHidden
    Behavior on opacity { NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic } }
    implicitHeight: root.minTouch + 12
    height: implicitHeight
    layer.enabled: false // see PERFORMANCE DISCIPLINE above - do not enable

    // Single edge-to-edge frosted bar (Apple-style: icons breathe directly on
    // one glass surface instead of two boxed pill clusters). GlassSurface
    // supplies the specular rim + ambient shadow, so no manual rim child.
    GlassSurface {
        id: glassBar
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter
        height: root.minTouch + 10
        cornerRadius: 20
        surfaceColor: root.colorSurfaceChrome
    }

    // Left cluster (transparent layout host on the glass bar)
    Rectangle {
        id: leftCluster
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 12
        height: root.minTouch + 8
        radius: 16
        color: "transparent"
        implicitWidth: Math.min(leftRow.implicitWidth + 12, Math.max(140, root.width - rightCluster.width - 36))
        width: implicitWidth
        clip: true

        Flickable {
            anchors.fill: parent
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            contentWidth: leftRow.implicitWidth
            contentHeight: height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            RowLayout {
                id: leftRow
                height: parent.height
                spacing: 2

            // Gallery
            Button {
                implicitHeight: root.minTouch
                implicitWidth: Math.max(root.minTouch, galIcon.implicitWidth + (root.isNarrowTablet ? 10 : 16))
                scale: pressed ? AnimaTokens.motionPressScale : 1.0
                Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                Accessible.name: qsTr("Gallery")
                onClicked: if (root.facade) root.facade.requestGallery()
                background: Rectangle { radius: 12; color: parent.pressed ? "#330A84FF" : "transparent" }
                contentItem: AnimaIcon {
                    id: galIcon
                    iconName: "gallery"
                    size: Math.max(20, Math.round(22 * root.uiScale))
                    fallbackText: root.isNarrowTablet ? qsTr("⌂") : qsTr("Gallery")
                    fallbackPixelSize: root.isNarrowTablet ? 17 : 13
                    fallbackFontWeight: Font.Normal
                    color: root.colorTextPrimary
                }
            }

            // Frosted-glass Mode Switcher Pill (Illustration | Animation | Comic)
            Button {
                id: modePill
                visible: root.modesEnabled
                implicitHeight: 44
                implicitWidth: Math.max(root.isNarrowTablet ? 64 : 76, modeLbl.implicitWidth + 18)
                scale: pressed ? AnimaTokens.motionPressScale : 1.0
                Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                Accessible.name: qsTr("Switch Studio Mode")
                onClicked: modeMenu.open()
                background: Rectangle {
                    radius: 22
                    color: parent.pressed ? "#440A84FF" : "#2E0A84FF"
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
                                    color: parent.isCurr ? "#380A84FF" : "transparent"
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

            // Mode-aware middle-left actions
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
                              { id: "tool_opts",   label: qsTr("Options"), shortLbl: qsTr("Opt"), icon: "tool-options" },
                              { id: "selection",   label: qsTr("Select"),  shortLbl: qsTr("Sel"), icon: "select" },
                              { id: "transform",   label: qsTr("Xform"),   shortLbl: qsTr("Xfm"), icon: "transform" }
                            ])
                delegate: Button {
                    readonly property bool isActive:
                        (modelData.id === "panels" && Boolean(root.comicFacade && root.comicFacade.activeComicTool === "panel_cut"))
                        || (modelData.id === "onion" && Boolean(root.timelineFacade && root.timelineFacade.onionSkinOpen))
                        || (modelData.id === "tool_opts" && Boolean(root.toolOptionsFacade && root.toolOptionsFacade.popoverOpen))
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, actIcon.implicitWidth + (root.isNarrowTablet ? 8 : 14))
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
                    background: Rectangle {
                        radius: 12
                        color: parent.isActive ? "#380A84FF" : (parent.pressed ? "#330A84FF" : "transparent")
                    }
                    contentItem: AnimaIcon {
                        id: actIcon
                        iconName: modelData.icon
                        size: Math.max(20, Math.round(22 * root.uiScale))
                        fallbackText: root.isNarrowTablet ? modelData.shortLbl : modelData.label
                        fallbackPixelSize: root.isNarrowTablet ? 11 : 13
                        fallbackFontWeight: Font.Normal
                        color: parent.isActive ? root.colorAccent : root.colorTextPrimary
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

    // Right cluster (mode-aware)
    Rectangle {
        id: rightCluster
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.rightMargin: 12
        height: root.minTouch + 8
        radius: 16
        color: "transparent"
        implicitWidth: rightRow.implicitWidth + 16
        width: implicitWidth

        RowLayout {
            id: rightRow
            anchors.centerIn: parent
            spacing: 4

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
                    readonly property bool active: modelData.isAction
                        ? false
                        : (modelData.id === "balloon"
                           ? Boolean(root.comicFacade && root.comicFacade.activeComicTool === "text_balloon")
                           : Boolean(root.facade && root.facade.activeTool === modelData.id))
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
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
                    background: Rectangle {
                        radius: 12
                        color: parent.active
                               ? "#380A84FF"
                               : (parent.pressed ? AnimaTokens.borderHairline : (parent.hovered ? AnimaTokens.borderHairline : (modelData.isAction ? AnimaTokens.borderHairline : "transparent")))
                        border.width: modelData.isAction ? 1 : 0
                        border.color: root.colorHairline
                    }
                    contentItem: AnimaIcon {
                        iconName: modelData.icon
                        size: Math.max(20, Math.round(24 * root.uiScale))
                        fallbackText: modelData.text
                        fallbackPixelSize: modelData.text.length > 1 ? 12 : 14
                        color: parent.active ? root.colorAccent : root.colorTextPrimary
                        // Active-tool tint cross-fades smoothly (110ms token).
                        Behavior on color {
                            ColorAnimation { duration: AnimaTokens.motionButtonMs; easing.type: Easing.OutCubic }
                        }
                    }
                }
            }

            Button {
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                hoverEnabled: true
                scale: pressed ? AnimaTokens.motionPressScale : 1.0
                Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                ToolTip.visible: hovered
                ToolTip.delay: 400
                ToolTip.text: qsTr("Layers")
                Accessible.name: qsTr("Layers")
                onClicked: if (root.facade) root.facade.toggleLayers()
                background: Rectangle { radius: 12; color: parent.pressed ? "#330A84FF" : (parent.hovered ? AnimaTokens.borderHairline : "transparent") }
                contentItem: AnimaIcon { iconName: "layers"; size: Math.max(20, Math.round(24 * root.uiScale)); fallbackText: qsTr("L"); fallbackPixelSize: 15; color: root.colorTextPrimary }
            }

            Button {
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                hoverEnabled: true
                scale: pressed ? AnimaTokens.motionPressScale : 1.0
                Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
                ToolTip.visible: hovered
                ToolTip.delay: 400
                ToolTip.text: qsTr("Active Color")
                Accessible.name: qsTr("Active Color")
                onClicked: if (root.facade) root.facade.toggleColor()
                background: Rectangle { radius: 12; color: parent.hovered ? AnimaTokens.borderHairline : "transparent" }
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
