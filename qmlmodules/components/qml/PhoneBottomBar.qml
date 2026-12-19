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
    readonly property int minTouch: 48
    readonly property color colorSurfaceChrome: "#D916161A"
    readonly property color colorHairline: "#1AFFFFFF"
    readonly property color colorTextPrimary: "#F4F4F8"
    readonly property color colorAccent: "#4DA3FF"

    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    height: 64
    radius: 20
    color: colorSurfaceChrome
    border.width: 1
    border.color: colorHairline

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 6

        Repeater {
            model: [
                { id: "brush",  text: qsTr("B"), name: qsTr("Brush") },
                { id: "smudge", text: qsTr("S"), name: qsTr("Smudge") },
                { id: "eraser", text: qsTr("E"), name: qsTr("Eraser") }
            ]
            delegate: Button {
                readonly property bool active: root.topBarFacade && root.topBarFacade.activeTool === modelData.id
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                Accessible.name: modelData.name
                onClicked: if (root.topBarFacade) root.topBarFacade.activateTool(modelData.id)
                background: Rectangle {
                    radius: 14
                    color: parent.active ? "#384DA3FF" : (parent.pressed ? "#22FFFFFF" : "transparent")
                }
                contentItem: Label {
                    text: modelData.text
                    color: parent.active ? root.colorAccent : root.colorTextPrimary
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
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
                color: parent.pressed ? "#334DA3FF" : "transparent"
            }
            contentItem: Label {
                text: qsTr("L")
                color: root.colorTextPrimary
                font.pixelSize: 16
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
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
                    width: 30
                    height: 30
                    radius: 15
                    color: root.topBarFacade ? root.topBarFacade.activeColor : root.colorAccent
                    border.width: 2
                    border.color: "#F4F4F8"
                }
            }
        }
    }
}
