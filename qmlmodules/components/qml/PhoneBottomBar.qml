/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Compact Phone (< 600dp) bottom thumb toolbar for v1.0.0 Core UI.
 * Figma 03_Phone_390x844 / PhoneBottomBar (1:557): 358x56 glass bar, radius 20,
 * top-bar chrome shadow, 5 slots at x=11/84/157/230/303 (44x40 visual, >= 44dp
 * hit) — Brush, Smudge, Eraser, Layers, 28dp Active Color dot. Animation and
 * Comic modes swap the middle slots for their mode-specific tools and drawer
 * triggers while keeping the same bar geometry.
 */
Item {
    id: root

    property var topBarFacade: null
    property var studioModeFacade: null
    property var timelineFacade: null
    property var comicFacade: null
    property var thumbSidebarFacade: null
    property var brushModel: null
    property var comicPagesModel: null
    property var comicDialogueModel: null
    property real uiScale: 1.0
    readonly property int activeMode: studioModeFacade ? studioModeFacade.activeMode : 0
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    //! Accent-derived press/active tint computed from AnimaTokens.accentBlue so
    //! no literal hex is introduced (the translucent-accent values are shared
    //! with out-of-scope files and cannot be minted as canonical tokens).
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    readonly property var illustrationSlots: [
        { id: "brush",  label: qsTr("Brush"),        icon: "brush",  glyph: qsTr("B"), kind: "tool" },
        { id: "smudge", label: qsTr("Smudge"),       icon: "smudge", glyph: qsTr("S"), kind: "tool" },
        { id: "eraser", label: qsTr("Eraser"),       icon: "eraser", glyph: qsTr("E"), kind: "tool" },
        { id: "layers", label: qsTr("Layers"),       icon: "layers", glyph: qsTr("L"), kind: "layers" },
        { id: "color",  label: qsTr("Active Color"), icon: "",       glyph: "",        kind: "color" }
    ]
    readonly property var animationSlots: [
        { id: "brush",   label: qsTr("Brush"),        icon: "brush",        glyph: qsTr("B"),  kind: "tool" },
        { id: "eraser",  label: qsTr("Eraser"),       icon: "eraser",       glyph: qsTr("E"),  kind: "tool" },
        { id: "add_key", label: qsTr("Add Keyframe"), icon: "keyframe-add", glyph: qsTr("+K"), kind: "action" },
        { id: "layers",  label: qsTr("Layers"),       icon: "layers",       glyph: qsTr("L"),  kind: "layers" },
        { id: "color",   label: qsTr("Active Color"), icon: "",             glyph: "",         kind: "color" }
    ]
    readonly property var comicSlots: [
        { id: "brush",    label: qsTr("Ink Brush"),       icon: "brush",         glyph: qsTr("I"), kind: "tool" },
        { id: "fill",     label: qsTr("Update Colorize"), icon: "colorize-mask", glyph: qsTr("F"), kind: "action" },
        { id: "balloon",  label: qsTr("Text / Balloon"),  icon: "balloon",       glyph: qsTr("T"), kind: "tool" },
        { id: "pages",    label: qsTr("Pages"),           icon: "gallery",       glyph: qsTr("P"), kind: "pages" },
        { id: "dialogue", label: qsTr("Dialogue"),        icon: "balloon",       glyph: qsTr("D"), kind: "dialogue" },
        { id: "layers",   label: qsTr("Layers"),          icon: "layers",        glyph: qsTr("L"), kind: "layers" },
        { id: "color",    label: qsTr("Active Color"),    icon: "",              glyph: "",        kind: "color" }
    ]
    readonly property var slots: activeMode === 1 ? animationSlots
                               : (activeMode === 2 ? comicSlots : illustrationSlots)
    readonly property real slotWidth: Math.max(44, Math.round(44 * uiScale))
    readonly property real slotSpacing: slots.length > 1
        ? Math.max(4, (root.width - 22 - root.slots.length * slotWidth) / (root.slots.length - 1))
        : 0

    Behavior on opacity { NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic } }
    // Figma PhoneBottomBar (1:557) = 358x56 bar; hit targets stay >= 44dp.
    height: Math.max(56, Math.round(56 * uiScale))

    GlassSurface {
        anchors.fill: parent
        cornerRadius: 20
        surfaceColor: AnimaTokens.glassBg
    }

    Flickable {
        id: slotFlick
        anchors.fill: parent
        contentWidth: Math.max(width, slotRow.width + 22)
        contentHeight: height
        interactive: contentWidth > width
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        Row {
            id: slotRow
            height: slotFlick.height
            x: Math.max(4, Math.round((slotFlick.width - width) / 2))
            spacing: root.slotSpacing

            Repeater {
                model: root.slots
                delegate: Button {
                    id: slotBtn
                    readonly property bool isActive:
                        modelData.kind === "tool"
                            ? (modelData.id === "balloon"
                               ? Boolean(root.comicFacade && root.comicFacade.activeComicTool === "text_balloon")
                               : Boolean(root.topBarFacade && root.topBarFacade.activeTool === modelData.id))
                            : modelData.kind === "pages"
                              ? Boolean(root.comicPagesModel && root.comicPagesModel.drawerOpen)
                              : modelData.kind === "dialogue"
                                ? Boolean(root.comicDialogueModel && root.comicDialogueModel.drawerOpen)
                                : false
                    implicitWidth: root.slotWidth
                    implicitHeight: Math.max(root.minTouch, 44)
                    anchors.verticalCenter: parent.verticalCenter
                    hoverEnabled: true
                    Accessible.name: modelData.label
                    onClicked: {
                        if (modelData.kind === "color") {
                            if (root.topBarFacade) root.topBarFacade.toggleColor()
                        } else if (modelData.kind === "layers") {
                            if (root.topBarFacade) root.topBarFacade.toggleLayers()
                        } else if (modelData.kind === "pages") {
                            if (root.comicPagesModel) root.comicPagesModel.drawerOpen = !root.comicPagesModel.drawerOpen
                        } else if (modelData.kind === "dialogue") {
                            if (root.comicDialogueModel) root.comicDialogueModel.drawerOpen = !root.comicDialogueModel.drawerOpen
                        } else if (modelData.id === "add_key" && root.timelineFacade) {
                            root.timelineFacade.addBlankFrame()
                        } else if (modelData.id === "fill" && root.comicFacade) {
                            root.comicFacade.updateColorizeMask()
                        } else if (modelData.id === "balloon" && root.comicFacade) {
                            root.comicFacade.selectTool("text_balloon")
                        } else if (root.topBarFacade) {
                            root.topBarFacade.activateTool(modelData.id)
                        }
                    }
                    onPressAndHold: if (modelData.id === "brush") brushQuickPopup.open()
                    scale: pressed ? AnimaTokens.motionPressScale : 1.0
                    Behavior on scale {
                        SpringAnimation {
                            spring: AnimaTokens.motionSpringStiffness
                            damping: AnimaTokens.motionSpringDamping
                            epsilon: 0.001
                        }
                    }
                    background: Item {
                        Rectangle {
                            visible: modelData.kind !== "color"
                            anchors.centerIn: parent
                            width: 44
                            height: 40
                            radius: AnimaTokens.radiusCard
                            color: slotBtn.isActive ? root.accentTint
                                 : modelData.kind === "action" ? AnimaTokens.controlFill
                                 : slotBtn.pressed ? AnimaTokens.controlFill
                                 : slotBtn.hovered ? AnimaTokens.controlFill
                                 : "transparent"
                            border.width: modelData.kind === "action" ? 1 : 0
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        Rectangle {
                            visible: modelData.kind === "color"
                            anchors.centerIn: parent
                            // Figma 1:578 Active Color dot = 28px in a 44x40 slot.
                            width: 28
                            height: 28
                            radius: 14
                            color: root.topBarFacade ? root.topBarFacade.activeColor : root.colorAccent
                            border.width: 2
                            border.color: AnimaTokens.textPrimary
                        }
                        AnimaIcon {
                            visible: modelData.kind !== "color"
                            anchors.centerIn: parent
                            iconName: modelData.icon
                            size: AnimaTokens.iconSize
                            fallbackText: modelData.glyph
                            fallbackPixelSize: 16
                            fallbackFontWeight: Font.DemiBold
                            color: slotBtn.isActive ? root.colorAccent : root.colorTextPrimary
                            Behavior on color {
                                ColorAnimation { duration: AnimaTokens.motionButtonMs; easing.type: Easing.OutCubic }
                            }
                        }
                    }
                }
            }
        }
    }

    // Long-press on Brush opens the compact size/opacity quick sheet
    // (Batch 15 parity; Desktop/tablet equivalent lives in ThumbSidebar).
    Popup {
        id: brushQuickPopup
        parent: root.parent
        modal: false
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        x: Math.max(8, root.x + root.width - width - 8)
        y: root.y - height - 8
        padding: 15
        background: GlassSurface {
            cornerRadius: AnimaTokens.radiusPopover
            surfaceColor: AnimaTokens.popoverBg
            shadowColor: AnimaTokens.popoverShadow
            shadowRadius: AnimaTokens.popoverShadowRadius
            shadowOffsetY: AnimaTokens.popoverShadowOffsetY
        }
        contentItem: ColumnLayout {
            spacing: 10
            width: Math.min(260, root.width - 32)
            Label {
                text: qsTr("Brush Size")
                color: root.colorTextSecondary
                font.pixelSize: 12
                Layout.fillWidth: true
            }
            CapsuleSlider {
                Layout.fillWidth: true
                implicitHeight: 44
                from: 1
                to: 500
                value: root.thumbSidebarFacade ? root.thumbSidebarFacade.brushSize : 1
                onMoved: if (root.thumbSidebarFacade) root.thumbSidebarFacade.brushSize = value
            }
            Label {
                text: qsTr("Opacity")
                color: root.colorTextSecondary
                font.pixelSize: 12
                Layout.fillWidth: true
            }
            CapsuleSlider {
                Layout.fillWidth: true
                implicitHeight: 44
                from: 0
                to: 1
                value: root.thumbSidebarFacade ? root.thumbSidebarFacade.brushOpacity : 1
                onMoved: if (root.thumbSidebarFacade) root.thumbSidebarFacade.brushOpacity = value
            }
        }
    }
}
