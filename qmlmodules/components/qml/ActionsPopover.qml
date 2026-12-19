/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Transient Actions / Settings popover for v1.0.0 Core UI.
 * Tabs: Canvas | Share/Export | Prefs.
 * Converts to a bottom sheet when width < 600dp.
 */
Popup {
    id: root

    property var actionsFacade: null
    readonly property bool isCompact: parent ? parent.width < 600 : false
    readonly property int minTouch: 44
    readonly property var tabs: ["Canvas", "Export", "Prefs"]

    readonly property color colorSurfacePopover: "#E61C1C22"
    readonly property color colorSurfaceCard: "#F22A2A32"
    readonly property color colorHairline: "#1AFFFFFF"
    readonly property color colorTextPrimary: "#F4F4F8"
    readonly property color colorTextSecondary: "#A9ABB8"

    visible: actionsFacade ? actionsFacade.popoverOpen : false
    modal: false
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    width: isCompact ? (parent ? parent.width : 360) : 340
    height: isCompact ? Math.min(460, parent ? parent.height * 0.65 : 420) : 440
    x: isCompact ? 0 : 16
    y: isCompact ? (parent ? parent.height - height : 0) : 64
    padding: 12

    onClosed: {
        if (root.actionsFacade && root.actionsFacade.popoverOpen) {
            root.actionsFacade.dismiss()
        }
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 160; easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 0.96; to: 1.0; duration: 160; easing.type: Easing.OutCubic }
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
            spacing: 4

            Repeater {
                model: root.tabs
                delegate: Button {
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    readonly property bool active: root.actionsFacade ? root.actionsFacade.activeTab === modelData : modelData === "Canvas"
                    onClicked: {
                        if (root.actionsFacade) {
                            root.actionsFacade.activeTab = modelData
                        }
                    }
                    background: Rectangle {
                        radius: 10
                        color: parent.active ? "#384DA3FF" : "transparent"
                    }
                    contentItem: Label {
                        text: modelData
                        color: parent.active ? root.colorTextPrimary : root.colorTextSecondary
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        // Canvas Tab
        ColumnLayout {
            visible: !root.actionsFacade || root.actionsFacade.activeTab === "Canvas"
            Layout.fillWidth: true
            spacing: 6

            Button {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Crop / Resize Canvas")
                onClicked: if (root.actionsFacade) root.actionsFacade.requestCropResize()
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                Button {
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: qsTr("Flip Horizontal")
                    onClicked: if (root.actionsFacade) root.actionsFacade.flipHorizontal()
                }
                Button {
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: qsTr("Flip Vertical")
                    onClicked: if (root.actionsFacade) root.actionsFacade.flipVertical()
                }
            }
            Button {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Canvas Information")
                onClicked: if (root.actionsFacade) root.actionsFacade.requestCanvasInfo()
            }
            Switch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Reference Window")
                checked: root.actionsFacade ? root.actionsFacade.referenceVisible : false
                onToggled: if (root.actionsFacade) root.actionsFacade.referenceVisible = checked
            }
            Switch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Guides & Assistants")
                checked: root.actionsFacade ? root.actionsFacade.guidesVisible : false
                onToggled: if (root.actionsFacade) root.actionsFacade.guidesVisible = checked
            }
            Switch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Soft Proof / Gamut Warning")
                checked: root.actionsFacade ? root.actionsFacade.softProofEnabled : false
                onToggled: if (root.actionsFacade) root.actionsFacade.softProofEnabled = checked
            }
        }

        // Share / Export Tab
        ColumnLayout {
            visible: root.actionsFacade && root.actionsFacade.activeTab === "Export"
            Layout.fillWidth: true
            spacing: 8

            Switch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Transparent Background")
                checked: root.actionsFacade ? root.actionsFacade.transparentBackground : false
                onToggled: if (root.actionsFacade) root.actionsFacade.transparentBackground = checked
            }

            Repeater {
                model: [
                    { fmt: "png", label: qsTr("Export PNG") },
                    { fmt: "jpg", label: qsTr("Export JPG") },
                    { fmt: "psd", label: qsTr("Export PSD") },
                    { fmt: "kra", label: qsTr("Export KRA") }
                ]
                delegate: Button {
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: modelData.label
                    onClicked: if (root.actionsFacade) root.actionsFacade.exportDocument(modelData.fmt)
                }
            }
        }

        // Prefs Tab
        ColumnLayout {
            visible: root.actionsFacade && root.actionsFacade.activeTab === "Prefs"
            Layout.fillWidth: true
            spacing: 8

            Switch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Right-Hand Thumb Sidebar")
                checked: root.actionsFacade ? root.actionsFacade.sidebarOnRight : false
                onToggled: if (root.actionsFacade) root.actionsFacade.sidebarOnRight = checked
            }
            Switch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Touch Gestures (2/3/4-Finger)")
                checked: root.actionsFacade ? root.actionsFacade.touchGesturesEnabled : true
                onToggled: if (root.actionsFacade) root.actionsFacade.touchGesturesEnabled = checked
            }
            Button {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Stylus Pressure Curve…")
                onClicked: if (root.actionsFacade) root.actionsFacade.openPressureCurve()
            }
        }

        Item { Layout.fillHeight: true }
    }
}
