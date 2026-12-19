/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Floating translucent TopBar for v1.0.0 Core UI (Tablet / Expanded mode).
 * Left cluster: Gallery, Actions, Adjustments, Selection, Transform.
 * Right cluster: Brush, Smudge, Eraser, Layers, Active Color dot.
 * Empty gap between clusters passes all events straight through to the canvas.
 */
Item {
    id: root

    property var facade: null
    readonly property int minTouch: 48
    readonly property color colorSurfaceChrome: "#C716161A"
    readonly property color colorHairline: "#1AFFFFFF"
    readonly property color colorTextPrimary: "#F4F4F8"
    readonly property color colorAccent: "#4DA3FF"

    readonly property bool isHidden: facade && facade.canvasOnly
    visible: opacity > 0.01
    opacity: isHidden ? 0.0 : 1.0
    enabled: !isHidden
    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    implicitHeight: 56
    height: implicitHeight

    // Left cluster
    Rectangle {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 12
        height: 52
        radius: 16
        color: root.colorSurfaceChrome
        border.width: 1
        border.color: root.colorHairline
        implicitWidth: leftRow.implicitWidth + 12
        width: implicitWidth

        RowLayout {
            id: leftRow
            anchors.centerIn: parent
            spacing: 2

            Repeater {
                model: [
                    { id: "gallery",     label: qsTr("Gallery") },
                    { id: "actions",     label: qsTr("Actions") },
                    { id: "adjustments", label: qsTr("Adjust") },
                    { id: "selection",   label: qsTr("Select") },
                    { id: "transform",   label: qsTr("Xform") }
                ]
                delegate: Button {
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, labelItem.implicitWidth + 18)
                    Accessible.name: modelData.label
                    onClicked: {
                        if (!root.facade) return
                        if (modelData.id === "gallery") root.facade.requestGallery()
                        else if (modelData.id === "actions") root.facade.toggleActions()
                        else if (modelData.id === "adjustments") root.facade.toggleAdjustments()
                        else if (modelData.id === "selection") root.facade.toggleSelection()
                        else if (modelData.id === "transform") root.facade.toggleTransform()
                    }
                    background: Rectangle {
                        radius: 12
                        color: parent.pressed ? "#334DA3FF" : "transparent"
                    }
                    contentItem: Label {
                        id: labelItem
                        text: modelData.label
                        color: root.colorTextPrimary
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }

    // Right cluster
    Rectangle {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.rightMargin: 12
        height: 52
        radius: 16
        color: root.colorSurfaceChrome
        border.width: 1
        border.color: root.colorHairline
        implicitWidth: rightRow.implicitWidth + 16
        width: implicitWidth

        RowLayout {
            id: rightRow
            anchors.centerIn: parent
            spacing: 4

            Repeater {
                model: [
                    { id: "brush",  text: qsTr("B"), name: qsTr("Brush") },
                    { id: "smudge", text: qsTr("S"), name: qsTr("Smudge") },
                    { id: "eraser", text: qsTr("E"), name: qsTr("Eraser") }
                ]
                delegate: Button {
                    readonly property bool active: root.facade && root.facade.activeTool === modelData.id
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    Accessible.name: modelData.name
                    onClicked: {
                        if (root.facade) {
                            root.facade.activateTool(modelData.id)
                        }
                    }
                    background: Rectangle {
                        radius: 12
                        color: parent.active ? "#384DA3FF" : (parent.pressed ? "#22FFFFFF" : "transparent")
                    }
                    contentItem: Label {
                        text: modelData.text
                        color: parent.active ? root.colorAccent : root.colorTextPrimary
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Button {
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Layers")
                onClicked: {
                    if (root.facade) {
                        root.facade.toggleLayers()
                    }
                }
                background: Rectangle {
                    radius: 12
                    color: parent.pressed ? "#334DA3FF" : "transparent"
                }
                contentItem: Label {
                    text: qsTr("L")
                    color: root.colorTextPrimary
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // Active color dot (>= 48dp hit target)
            Button {
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Active Color")
                onClicked: {
                    if (root.facade) {
                        root.facade.toggleColor()
                    }
                }
                background: Rectangle { color: "transparent" }
                contentItem: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: 28
                        height: 28
                        radius: 14
                        color: root.facade ? root.facade.activeColor : root.colorAccent
                        border.width: 2
                        border.color: "#F4F4F8"
                    }
                }
            }
        }
    }
}
