/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Tabbed transient Color Studio popover for Phase 4 (Disc, Square, Harmony, Palettes).
 * Supports detachable mini-palette in expanded (tablet/desktop) mode and
 * swipe-down bottom sheet layout in compact (phone) mode.
 */
Item {
    id: root

    property var colorFacade: null
    property real uiScale: 1.0
    property int contextualBottomMargin: 24
    readonly property bool isCompact: width < 600
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property var tabs: ["Disc", "Square", "Harmony", "Palettes"]

    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    //! Accent-derived press/active tints computed from AnimaTokens.accentBlue so
    //! no literal hex is introduced (translucent-accent values are shared with
    //! out-of-scope files and cannot be minted as canonical tokens).
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    Popup {
        id: studioPopup
        visible: root.colorFacade ? root.colorFacade.popoverOpen : false
        modal: false
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        width: root.isCompact ? root.width : 300
        height: root.isCompact ? Math.min(460, root.height * 0.65) : 368
        x: root.isCompact ? 0 : root.width - width - 16
        y: root.isCompact ? root.height - height : 64
        padding: 12

        onClosed: {
            if (root.colorFacade && root.colorFacade.popoverOpen) {
                root.colorFacade.dismissOnCanvasTouch()
            }
        }

        enter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic }
                NumberAnimation { property: "scale"; from: 0.96; to: 1.0; duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic }
            }
        }
        exit: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.OutCubic }
                NumberAnimation { property: "scale"; from: 1.0; to: 0.96; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.OutCubic }
            }
        }

        background: GlassSurface { radius: 18 }

        ColumnLayout {
            anchors.fill: parent
            spacing: 10

            // Compact phone swipe-down drag handle
            Rectangle {
                visible: root.isCompact
                Layout.alignment: Qt.AlignHCenter
                width: 40
                height: 4
                radius: 2
                color: AnimaTokens.controlFillStrong

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -12
                    property real startY: 0
                    onPressed: (mouse) => { startY = mouse.y }
                    onReleased: (mouse) => {
                        if (mouse.y - startY > 40) {
                            studioPopup.close()
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                // Foreground / Background swap chip
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    Accessible.name: qsTr("Swap Colors")
                    onClicked: {
                        if (root.colorFacade) {
                            root.colorFacade.swapColors()
                        }
                    }
                    background: Rectangle {
                        radius: 10
                        color: root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline
                    }
                    contentItem: Item {
                        Rectangle {
                            width: 18
                            height: 18
                            radius: 9
                            x: 16
                            y: 16
                            color: root.colorFacade ? root.colorFacade.backgroundColor : AnimaTokens.textPrimary
                            border.width: 1
                            border.color: root.colorHairline
                        }
                        Rectangle {
                            width: 20
                            height: 20
                            radius: 10
                            x: 8
                            y: 8
                            color: root.colorFacade ? root.colorFacade.foregroundColor : root.colorAccent
                            border.width: 1.5
                            border.color: AnimaTokens.textPrimary
                        }
                    }
                }

                Label {
                    text: qsTr("Color")
                    color: root.colorTextPrimary
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    Layout.fillWidth: true
                }

                Button {
                    visible: !root.isCompact
                    text: (root.colorFacade && root.colorFacade.miniPaletteDetached) ? qsTr("Docked") : qsTr("Detach")
                    implicitHeight: root.minTouch
                    onClicked: {
                        if (root.colorFacade) {
                            root.colorFacade.miniPaletteDetached = !root.colorFacade.miniPaletteDetached
                        }
                    }
                    background: Rectangle {
                        radius: 10
                        color: (root.colorFacade && root.colorFacade.miniPaletteDetached) ? root.accentTint : root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline
                    }
                    contentItem: Label {
                        text: parent.text
                        color: root.colorTextPrimary
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 10
                        rightPadding: 10
                    }
                }

                Button {
                    text: qsTr("×")
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    Accessible.name: qsTr("Close Color Studio")
                    onClicked: studioPopup.close()
                    background: Rectangle {
                        radius: 10
                        color: parent.pressed ? AnimaTokens.controlFillStrong : "transparent"
                    }
                    contentItem: Label {
                        text: parent.text
                        color: root.colorTextPrimary
                        font.pixelSize: 18
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            // Tab bar: Disc | Square | Harmony | Palettes
            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Repeater {
                    model: root.tabs
                    delegate: Button {
                        Layout.fillWidth: true
                        implicitHeight: root.minTouch
                        readonly property bool active: root.colorFacade ? root.colorFacade.activeTab === modelData : modelData === "Disc"
                        onClicked: {
                            if (root.colorFacade) {
                                root.colorFacade.activeTab = modelData
                            }
                        }
                        background: Rectangle {
                            radius: 10
                            color: parent.active ? root.accentTint : "transparent"
                        }
                        contentItem: Label {
                            text: modelData
                            color: parent.active ? root.colorTextPrimary : root.colorTextSecondary
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            // Active Tab Content (color-managed GL backend attaches in host)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: root.colorSurfaceCard
                border.width: 1
                border.color: root.colorHairline

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Label {
                        text: (root.colorFacade ? root.colorFacade.activeTab : "Disc") + qsTr(" Selector")
                        color: root.colorTextSecondary
                        font.pixelSize: 12
                        visible: !root.colorFacade || root.colorFacade.activeTab !== "Palettes"
                    }

                    // Swatch grid shown in Palettes tab and Harmony preview
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 4
                        rowSpacing: 8
                        columnSpacing: 8
                        visible: root.colorFacade && (root.colorFacade.activeTab === "Palettes" || root.colorFacade.activeTab === "Harmony")

                        Repeater {
                            model: !root.colorFacade ? []
                                 : (root.colorFacade.activeTab === "Harmony" ? root.colorFacade.harmonyColors() : root.colorFacade.paletteSwatches)
                            delegate: Button {
                                Layout.fillWidth: true
                                implicitHeight: root.minTouch
                                onClicked: {
                                    if (root.colorFacade) {
                                        root.colorFacade.foregroundColor = modelData
                                    }
                                }
                                background: Rectangle {
                                    radius: 10
                                    color: modelData
                                    border.width: 1
                                    border.color: root.colorHairline
                                }
                            }
                        }
                    }

                    // Compact HSL/Value preview ring placeholder for Disc / Square
                    Rectangle {
                        Layout.alignment: Qt.AlignHCenter
                        width: 168
                        height: 168
                        radius: (root.colorFacade && root.colorFacade.activeTab === "Square") ? 14 : 84
                        visible: !root.colorFacade || root.colorFacade.activeTab === "Disc" || root.colorFacade.activeTab === "Square"
                        color: root.colorFacade ? root.colorFacade.foregroundColor : root.colorAccent
                        border.width: 14
                        border.color: AnimaTokens.borderHairline
                    }

                    Item { Layout.fillHeight: true }
                }
            }
        }
    }

    // Detachable floating mini-palette (tablet / desktop expanded mode only)
    Rectangle {
        id: miniPalette
        visible: !root.isCompact && root.colorFacade && root.colorFacade.miniPaletteDetached
        width: 224
        height: 60
        radius: 30
        x: Math.max(16, root.width - width - 24)
        y: Math.max(16, root.height - height - root.contextualBottomMargin)
        color: root.colorSurfacePopover
        border.width: 1
        border.color: root.colorHairline

        DragHandler {
            target: miniPalette
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 6

            Repeater {
                model: root.colorFacade ? root.colorFacade.paletteSwatches.slice(0, 4) : []
                delegate: Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    onClicked: {
                        if (root.colorFacade) {
                            root.colorFacade.foregroundColor = modelData
                        }
                    }
                    background: Rectangle {
                        radius: 22
                        color: modelData
                        border.width: 1
                        border.color: root.colorHairline
                    }
                }
            }
        }
    }
}
