/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Floating contextual bottom pill for v2.0.0 Comic Mode.
 * Tools: Panel Cut / Gutter, Vector Node Edit, Text / Word Balloon,
 * Screentone / Halftone, Colorize Mask (Update / Convert), and
 * Perspective / Panel Assistants toggle.
 */
Rectangle {
    id: root

    property var comicFacade: null
    property var perspectiveFacade: null
    property real uiScale: 1.0
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    height: Math.max(52, Math.round(60 * uiScale))
    radius: 18
    color: colorSurfacePopover
    border.width: 1
    border.color: colorHairline
    implicitWidth: Math.min(parent ? parent.width - 24 : 820, comicRow.implicitWidth + 16)
    width: implicitWidth

    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

    Flickable {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        contentWidth: comicRow.implicitWidth
        contentHeight: height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        RowLayout {
            id: comicRow
            height: parent.height
            spacing: 4

            Repeater {
                model: [
                    { id: "panel_cut",    label: qsTr("Panel Cut") },
                    { id: "vector_node",  label: qsTr("Node Edit") },
                    { id: "text_balloon", label: qsTr("Balloon") },
                    { id: "screentone",   label: qsTr("Halftone") }
                ]
                delegate: Button {
                    readonly property bool isActive: root.comicFacade && root.comicFacade.activeComicTool === modelData.id
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, lbl.implicitWidth + 16)
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: modelData.label
                    onClicked: if (root.comicFacade) root.comicFacade.selectTool(modelData.id)
                    background: Rectangle {
                        radius: 12
                        color: parent.isActive ? root.accentTint : (parent.hovered ? AnimaTokens.borderHairline : "transparent")
                    }
                    contentItem: Label {
                        id: lbl
                        text: modelData.label
                        color: parent.isActive ? root.colorAccent : root.colorTextPrimary
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Rectangle { width: 1; height: 28; color: root.colorHairline }

            IosSwitch {
                text: qsTr("Assistants")
                implicitHeight: root.minTouch
                checked: root.comicFacade ? root.comicFacade.assistantsEnabled : false
                onToggled: if (root.comicFacade) root.comicFacade.assistantsEnabled = checked
            }

            Button {
                implicitHeight: root.minTouch
                implicitWidth: Math.max(root.minTouch, perspLbl.implicitWidth + 14)
                onClicked: if (root.perspectiveFacade) root.perspectiveFacade.popoverOpen = true
                Accessible.name: qsTr("Perspective guides")
                background: Rectangle { radius: 12; color: root.colorSurfaceCard; border.width: 1; border.color: root.colorHairline }
                contentItem: Label { id: perspLbl; text: qsTr("Perspective"); color: root.colorTextPrimary; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }

            Button {
                implicitHeight: root.minTouch
                implicitWidth: Math.max(root.minTouch, updLbl.implicitWidth + 14)
                onClicked: if (root.comicFacade) root.comicFacade.updateColorizeMask()
                background: Rectangle { radius: 12; color: root.colorSurfaceCard; border.width: 1; border.color: root.colorHairline }
                contentItem: Label { id: updLbl; text: qsTr("Update Mask"); color: root.colorTextPrimary; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }

            Button {
                implicitHeight: root.minTouch
                implicitWidth: Math.max(root.minTouch, convLbl.implicitWidth + 14)
                onClicked: if (root.comicFacade) root.comicFacade.convertColorizeMaskToPaint()
                background: Rectangle { radius: 12; color: root.colorAccent }
                contentItem: Label { id: convLbl; text: qsTr("Convert"); color: root.colorTextPrimary; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            }
        }
    }
}
