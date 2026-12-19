/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Compact Phone (< 600dp) bottom thumb toolbar for v1.0.0 Core UI.
 * Holds primary drawing tools: Brush, Smudge, Eraser, Layers, Active Color dot.
 * All touch targets >= 48dp.
 */
Rectangle {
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
    readonly property int minTouch: Math.max(44, Math.round(48 * uiScale))
    readonly property color colorSurfaceChrome: AnimaTokens.glassBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    //! Accent-derived press/active tint computed from AnimaTokens.accentBlue so
    //! no literal hex is introduced (the translucent-accent values are shared
    //! with out-of-scope files and cannot be minted as canonical tokens).
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    Behavior on opacity { NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic } }
    // Figma PhoneBottomBar (1:557) = 358x56 bar; hit targets stay >= 44dp.
    height: Math.max(56, Math.round(56 * uiScale))
    radius: 20
    color: colorSurfaceChrome
    border.width: 1
    border.color: colorHairline

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 6

        // Phone parity (Batch 15): Undo/Redo + Brush Library & quick size/opacity.
        Button {
            Layout.preferredWidth: root.minTouch
            implicitHeight: root.minTouch
            Accessible.name: qsTr("Undo")
            enabled: root.thumbSidebarFacade ? Boolean(root.thumbSidebarFacade.canUndo) : false
            onClicked: if (root.thumbSidebarFacade) root.thumbSidebarFacade.undo()
            background: Rectangle {
                radius: 14
                color: parent.pressed ? root.accentTint : "transparent"
            }
            contentItem: AnimaIcon {
                iconName: "undo"
                size: AnimaTokens.iconSize
                fallbackText: qsTr("↶")
                fallbackPixelSize: 16
                fallbackFontWeight: Font.DemiBold
                color: parent.enabled ? root.colorTextPrimary : AnimaTokens.textSecondary
            }
        }

        Button {
            Layout.preferredWidth: root.minTouch
            implicitHeight: root.minTouch
            Accessible.name: qsTr("Redo")
            enabled: root.thumbSidebarFacade ? Boolean(root.thumbSidebarFacade.canRedo) : false
            onClicked: if (root.thumbSidebarFacade) root.thumbSidebarFacade.redo()
            background: Rectangle {
                radius: 14
                color: parent.pressed ? root.accentTint : "transparent"
            }
            contentItem: AnimaIcon {
                iconName: "redo"
                size: AnimaTokens.iconSize
                fallbackText: qsTr("↷")
                fallbackPixelSize: 16
                fallbackFontWeight: Font.DemiBold
                color: parent.enabled ? root.colorTextPrimary : AnimaTokens.textSecondary
            }
        }

        Button {
            Layout.preferredWidth: Math.max(root.minTouch, brushSizeLbl.implicitWidth + 40)
            implicitHeight: root.minTouch
            Accessible.name: qsTr("Brush size and opacity")
            onClicked: brushQuickPopup.open()
            background: Rectangle {
                radius: 14
                color: brushQuickPopup.visible ? root.accentTint : "transparent"
                border.width: 1
                border.color: root.colorHairline
            }
            contentItem: RowLayout {
                spacing: 4
                AnimaIcon {
                    iconName: "brush-library"
                    size: AnimaTokens.iconSize
                    fallbackText: qsTr("🖌")
                    fallbackPixelSize: 14
                    color: root.colorTextPrimary
                }
                Label {
                    id: brushSizeLbl
                    text: root.thumbSidebarFacade ? Math.round(root.thumbSidebarFacade.brushSize) + "px" : ""
                    color: root.colorTextSecondary
                    font.pixelSize: 11
                }
            }
        }

        Popup {
            id: brushQuickPopup
            parent: root.parent
            modal: false
            closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
            x: Math.max(8, root.x + root.width - width - 8)
            y: root.y - height - 8
            padding: 12
            background: Rectangle {
                radius: 16
                color: AnimaTokens.popoverBg
                border.width: 1
                border.color: root.colorHairline
            }
            contentItem: Column {
                spacing: 6
                width: 260
                Label {
                    text: qsTr("Brush Size")
                    color: root.colorTextSecondary
                    font.pixelSize: 12
                }
                CapsuleSlider {
                    width: parent.width
                    implicitHeight: 32
                    from: 1
                    to: 500
                    value: root.thumbSidebarFacade ? root.thumbSidebarFacade.brushSize : 1
                    onMoved: if (root.thumbSidebarFacade) root.thumbSidebarFacade.brushSize = value
                }
                Label {
                    text: qsTr("Opacity")
                    color: root.colorTextSecondary
                    font.pixelSize: 12
                }
                CapsuleSlider {
                    width: parent.width
                    implicitHeight: 32
                    from: 0
                    to: 1
                    value: root.thumbSidebarFacade ? root.thumbSidebarFacade.brushOpacity : 1
                    onMoved: if (root.thumbSidebarFacade) root.thumbSidebarFacade.brushOpacity = value
                }
            }
        }

        Button {
            Layout.preferredWidth: root.minTouch
            implicitHeight: root.minTouch
            Accessible.name: qsTr("Brush Library")
            onClicked: if (root.brushModel) root.brushModel.popoverOpen = true
            background: Rectangle {
                radius: 14
                color: parent.pressed ? root.accentTint : "transparent"
            }
            contentItem: AnimaIcon {
                iconName: "brush-library"
                size: AnimaTokens.iconSize
                fallbackText: qsTr("🖌")
                fallbackPixelSize: 16
                fallbackFontWeight: Font.DemiBold
                color: root.colorTextPrimary
            }
        }

        Repeater {
            model: root.activeMode === 1
                   ? [
                       { id: "brush",   text: qsTr("B"),  name: qsTr("Brush"),        icon: "brush",        isAction: false },
                       { id: "eraser",  text: qsTr("E"),  name: qsTr("Eraser"),       icon: "eraser",       isAction: false },
                       { id: "add_key", text: qsTr("+K"), name: qsTr("Add Keyframe"), icon: "keyframe-add", isAction: true }
                     ]
                   : (root.activeMode === 2
                      ? [
                          { id: "brush",   text: qsTr("I"), name: qsTr("Ink Brush"),       icon: "brush",         isAction: false },
                          { id: "fill",    text: qsTr("F"), name: qsTr("Update Colorize"), icon: "colorize-mask", isAction: true },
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
                       : Boolean(root.topBarFacade && root.topBarFacade.activeTool === modelData.id))
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                Accessible.name: modelData.name
                onClicked: {
                    if (modelData.id === "add_key" && root.timelineFacade) {
                        root.timelineFacade.addBlankFrame()
                    } else if (modelData.id === "fill" && root.comicFacade) {
                        root.comicFacade.updateColorizeMask()
                    } else if (modelData.id === "balloon" && root.comicFacade) {
                        root.comicFacade.selectTool("text_balloon")
                    } else if (root.topBarFacade) {
                        root.topBarFacade.activateTool(modelData.id)
                    }
                }
                background: Rectangle {
                    radius: 14
                    color: parent.active
                           ? root.accentTint
                           : (modelData.isAction ? AnimaTokens.borderHairline : (parent.pressed ? AnimaTokens.borderHairline : "transparent"))
                    border.width: modelData.isAction ? 1 : 0
                    border.color: root.colorHairline
                }
                contentItem: AnimaIcon {
                    iconName: modelData.icon
                    size: AnimaTokens.iconSize
                    fallbackText: modelData.text
                    fallbackPixelSize: 16
                    fallbackFontWeight: Font.DemiBold
                    color: parent.active ? root.colorAccent : root.colorTextPrimary
                    // Active-tool tint cross-fades smoothly (110ms token).
                    Behavior on color {
                        ColorAnimation { duration: AnimaTokens.motionButtonMs; easing.type: Easing.OutCubic }
                    }
                }
            }
        }

        Button {
            Layout.fillWidth: true
            implicitHeight: root.minTouch
            Accessible.name: qsTr("Layers")
            onClicked: if (root.topBarFacade) root.topBarFacade.toggleLayers()
            background: Rectangle {
                radius: 14
                color: parent.pressed ? root.accentTint : "transparent"
            }
            contentItem: AnimaIcon {
                iconName: "layers"
                size: AnimaTokens.iconSize
                fallbackText: qsTr("L")
                fallbackPixelSize: 16
                fallbackFontWeight: Font.DemiBold
                color: root.colorTextPrimary
            }
        }

        // Comic Mode drawer triggers (Batch 16)
        Button {
            visible: root.activeMode === 2
            Layout.preferredWidth: root.minTouch
            implicitHeight: root.minTouch
            Accessible.name: qsTr("Pages")
            onClicked: if (root.comicPagesModel) root.comicPagesModel.drawerOpen = !root.comicPagesModel.drawerOpen
            background: Rectangle {
                radius: 14
                color: root.comicPagesModel && root.comicPagesModel.drawerOpen
                       ? root.accentTint : "transparent"
            }
            contentItem: AnimaIcon {
                iconName: "gallery"
                size: AnimaTokens.iconSize
                fallbackText: qsTr("P")
                fallbackPixelSize: 16
                fallbackFontWeight: Font.DemiBold
                color: root.colorTextPrimary
            }
        }

        Button {
            visible: root.activeMode === 2
            Layout.preferredWidth: root.minTouch
            implicitHeight: root.minTouch
            Accessible.name: qsTr("Dialogue")
            onClicked: if (root.comicDialogueModel) root.comicDialogueModel.drawerOpen = !root.comicDialogueModel.drawerOpen
            background: Rectangle {
                radius: 14
                color: root.comicDialogueModel && root.comicDialogueModel.drawerOpen
                       ? root.accentTint : "transparent"
            }
            contentItem: AnimaIcon {
                iconName: "balloon"
                size: AnimaTokens.iconSize
                fallbackText: qsTr("D")
                fallbackPixelSize: 16
                fallbackFontWeight: Font.DemiBold
                color: root.colorTextPrimary
            }
        }

        Button {
            Layout.fillWidth: true
            implicitHeight: root.minTouch
            Accessible.name: qsTr("Active Color")
            onClicked: if (root.topBarFacade) root.topBarFacade.toggleColor()
            background: Rectangle { color: "transparent" }
            contentItem: Item {
                Rectangle {
                    anchors.centerIn: parent
                    // Figma 1:578 Active Color dot = 28px in a 44x40 slot.
                    width: 28
                    height: 28
                    radius: 14
                    color: root.topBarFacade ? root.topBarFacade.activeColor : root.colorAccent
                    border.width: 2
                    border.color: AnimaTokens.textPrimary
                }
            }
        }
    }
}
