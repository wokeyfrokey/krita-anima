/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * QML Radial Quick Menu prototype replacing KisPopupPalette (legacy kept as fallback).
 * Combines 6 customizable radial action slots with a compact favorite-brush inner ring.
 */
Item {
    id: root

    property var menuFacade: null
    property real uiScale: 1.0
    readonly property int minTouch: Math.max(44, Math.round(48 * uiScale))
    readonly property real outerRadius: 112
    readonly property real innerRadius: 56

    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)
    readonly property color accentTintStrong: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.27)

    readonly property bool isOpen: menuFacade ? menuFacade.menuOpen : false
    visible: opacity > 0.01
    opacity: isOpen ? 1.0 : 0.0
    enabled: isOpen
    anchors.fill: parent

    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

    // Tap anywhere outside radial controls to dismiss
    MouseArea {
        anchors.fill: parent
        onClicked: {
            if (root.menuFacade) {
                root.menuFacade.dismiss()
            }
        }
    }

    Item {
        id: wheel
        width: (root.outerRadius + 56) * 2
        height: (root.outerRadius + 56) * 2
        x: Math.max(8, Math.min(root.width - width - 8, (root.menuFacade ? root.menuFacade.anchorPoint.x : root.width / 2) - width / 2))
        y: Math.max(8, Math.min(root.height - height - 8, (root.menuFacade ? root.menuFacade.anchorPoint.y : root.height / 2) - height / 2))

        readonly property real cx: width / 2
        readonly property real cy: height / 2

        // Translucent backdrop ring
        Rectangle {
            anchors.centerIn: parent
            width: root.outerRadius * 2 + 24
            height: width
            radius: width / 2
            color: root.colorSurfacePopover
            border.width: 1
            border.color: root.colorHairline
        }

        // Center close button
        Button {
            width: root.minTouch
            height: root.minTouch
            x: wheel.cx - width / 2
            y: wheel.cy - height / 2
            text: qsTr("×")
            Accessible.name: qsTr("Close Quick Menu")
            onClicked: {
                if (root.menuFacade) {
                    root.menuFacade.dismiss()
                }
            }
            background: Rectangle {
                radius: 24
                color: parent.pressed ? root.accentTintStrong : root.colorSurfaceCard
                border.width: 1
                border.color: root.colorHairline
            }
            contentItem: Label {
                text: parent.text
                color: root.colorTextPrimary
                font.pixelSize: 18
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Outer ring: customizable radial action slots
        Repeater {
            model: root.menuFacade ? root.menuFacade.actionSlots : []
            delegate: Button {
                readonly property int total: root.menuFacade ? Math.max(1, root.menuFacade.actionSlots.length) : 1
                readonly property real angle: (index / total) * Math.PI * 2 - Math.PI / 2
                width: 88
                height: root.minTouch
                x: wheel.cx + Math.cos(angle) * root.outerRadius - width / 2
                y: wheel.cy + Math.sin(angle) * root.outerRadius - height / 2
                text: modelData.label
                onClicked: {
                    if (root.menuFacade) {
                        root.menuFacade.triggerSlot(modelData.id)
                    }
                }
                background: Rectangle {
                    radius: 14
                    color: parent.pressed ? root.accentTintStrong : root.colorSurfaceCard
                    border.width: 1
                    border.color: root.colorHairline
                }
                contentItem: Label {
                    text: parent.text
                    color: root.colorTextPrimary
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    elide: Text.ElideRight
                }
            }
        }

        // Inner ring: compact favorite brushes
        Repeater {
            model: root.menuFacade ? root.menuFacade.favoriteBrushes : []
            delegate: Button {
                readonly property int total: root.menuFacade ? Math.max(1, root.menuFacade.favoriteBrushes.length) : 1
                readonly property real angle: (index / total) * Math.PI * 2 - Math.PI / 2
                width: 44
                height: 44
                x: wheel.cx + Math.cos(angle) * root.innerRadius - width / 2
                y: wheel.cy + Math.sin(angle) * root.innerRadius - height / 2
                text: modelData.label
                onClicked: {
                    if (root.menuFacade) {
                        root.menuFacade.selectFavoriteBrush(modelData.presetId)
                    }
                }
                background: Rectangle {
                    radius: 22
                    color: parent.pressed ? root.colorAccent : root.accentTint
                    border.width: 1
                    border.color: root.colorHairline
                }
                contentItem: Label {
                    text: parent.text
                    color: root.colorTextPrimary
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
