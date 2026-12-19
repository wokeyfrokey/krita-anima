/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Dynamic transient Tool Options popover (and phone bottom sheet < 600dp)
 * for non-brush tools: Shape, Gradient, Smart Patch, Assistant Editor,
 * Vector Path Edit, and Text.
 */
Popup {
    id: root

    property var toolOptionsFacade: null
    property real uiScale: 1.0
    readonly property bool isCompact: parent ? parent.width < 600 : false
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))

    readonly property color colorSurfacePopover: "#E61C1C22"
    readonly property color colorSurfaceCard: "#F22A2A32"
    readonly property color colorHairline: "#1AFFFFFF"
    readonly property color colorTextPrimary: "#F4F4F8"
    readonly property color colorTextSecondary: "#A9ABB8"
    readonly property color colorAccent: "#4DA3FF"

    visible: toolOptionsFacade ? toolOptionsFacade.popoverOpen : false
    modal: false
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    width: isCompact ? (parent ? parent.width : 360) : 340
    height: isCompact ? Math.min(420, parent ? parent.height * 0.6 : 400) : 380
    x: isCompact ? 0 : 120
    y: isCompact ? (parent ? parent.height - height : 0) : 64
    padding: 12

    onClosed: {
        if (root.toolOptionsFacade && root.toolOptionsFacade.popoverOpen) {
            root.toolOptionsFacade.dismiss()
        }
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 150; easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 0.96; to: 1.0; duration: 150; easing.type: Easing.OutCubic }
        }
    }
    exit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 140; easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 1.0; to: 0.96; duration: 140; easing.type: Easing.OutCubic }
        }
    }

    background: Rectangle {
        radius: 18
        color: root.colorSurfacePopover
        border.width: 1
        border.color: root.colorHairline
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 10

        // Compact phone swipe-down dismiss handle
        Rectangle {
            visible: root.isCompact
            Layout.alignment: Qt.AlignHCenter
            width: 40
            height: 4
            radius: 2
            color: "#55FFFFFF"

            MouseArea {
                anchors.fill: parent
                anchors.margins: -12
                property real startY: 0
                onPressed: (mouse) => { startY = mouse.y }
                onReleased: (mouse) => {
                    if (mouse.y - startY > 40) {
                        root.close()
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true

            Label {
                text: root.toolOptionsFacade ? root.toolOptionsFacade.activeToolTitle : qsTr("Tool Options")
                color: root.colorTextPrimary
                font.pixelSize: 16
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }

            Button {
                text: qsTr("×")
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Close Tool Options")
                onClicked: root.close()
                background: Rectangle {
                    radius: 10
                    color: parent.pressed ? "#33FFFFFF" : "transparent"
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

        // Quick tool selector strip
        Flickable {
            Layout.fillWidth: true
            Layout.preferredHeight: root.minTouch
            contentWidth: toolStrip.implicitWidth
            clip: true

            RowLayout {
                id: toolStrip
                spacing: 6

                Repeater {
                    model: [
                        { id: "shape", label: qsTr("Shape") },
                        { id: "gradient", label: qsTr("Gradient") },
                        { id: "smart_patch", label: qsTr("Patch") },
                        { id: "assistant", label: qsTr("Assistant") },
                        { id: "vector_path", label: qsTr("Path") },
                        { id: "text", label: qsTr("Text") }
                    ]
                    delegate: Button {
                        readonly property bool active: root.toolOptionsFacade && root.toolOptionsFacade.activeToolId === modelData.id
                        implicitHeight: root.minTouch
                        implicitWidth: Math.max(root.minTouch, chipLabel.implicitWidth + 16)
                        onClicked: if (root.toolOptionsFacade) root.toolOptionsFacade.activeToolId = modelData.id
                        background: Rectangle {
                            radius: 10
                            color: parent.active ? "#384DA3FF" : root.colorSurfaceCard
                            border.width: 1
                            border.color: parent.active ? root.colorAccent : root.colorHairline
                        }
                        contentItem: Label {
                            id: chipLabel
                            text: modelData.label
                            color: root.colorTextPrimary
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: root.toolOptionsFacade ? root.toolOptionsFacade.options : []

            delegate: Item {
                width: ListView.view.width
                height: modelData.type === "slider" ? 68 : root.minTouch

                Switch {
                    visible: modelData.type === "toggle"
                    anchors.fill: parent
                    text: modelData.label
                    checked: Boolean(modelData.value)
                    onToggled: if (root.toolOptionsFacade) root.toolOptionsFacade.updateOption(modelData.key, checked)
                }

                Button {
                    visible: modelData.type === "action"
                    anchors.fill: parent
                    text: modelData.label
                    onClicked: if (root.toolOptionsFacade) root.toolOptionsFacade.updateOption(modelData.key, true)
                    background: Rectangle {
                        radius: 10
                        color: parent.pressed ? "#384DA3FF" : root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline
                    }
                    contentItem: Label {
                        text: parent.text
                        color: root.colorTextPrimary
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                ColumnLayout {
                    visible: modelData.type === "slider"
                    anchors.fill: parent
                    spacing: 2

                    Label {
                        text: modelData.label
                        color: root.colorTextSecondary
                        font.pixelSize: 12
                    }

                    Slider {
                        Layout.fillWidth: true
                        implicitHeight: root.minTouch
                        from: 0.0
                        to: 1.0
                        value: Number(modelData.value)
                        onMoved: if (root.toolOptionsFacade) root.toolOptionsFacade.updateOption(modelData.key, value)
                    }
                }
            }
        }
    }
}
