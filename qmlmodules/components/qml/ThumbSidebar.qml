/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Floating Edge Thumb Sidebar overlay for Phase 2 MVP.
 * Transparent outside chromePanel so touch/stylus events pass directly to
 * KisOpenGLCanvas2. All interactive targets are >= 48dp.
 */
Item {
    id: root

    property var facade: null
    property var timelineFacade: null
    property bool animationMode: false
    property real uiScale: 1.0
    readonly property bool alignRight: facade ? facade.alignRight : false
    readonly property int minTouch: Math.max(44, Math.round(48 * uiScale))
    readonly property color colorSurfaceChrome: "#C716161A"
    readonly property color colorHairline: "#1AFFFFFF"
    readonly property color colorTextPrimary: "#F4F4F8"
    readonly property color colorAccent: "#4DA3FF"

    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

    Rectangle {
        id: chromePanel
        width: Math.max(52, Math.round(56 * root.uiScale))
        radius: 16
        color: root.colorSurfaceChrome
        border.width: 1
        border.color: root.colorHairline
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: root.alignRight ? undefined : parent.left
        anchors.right: root.alignRight ? parent.right : undefined
        anchors.margins: 8
        implicitHeight: layout.implicitHeight + 16
        height: implicitHeight

        ColumnLayout {
            id: layout
            anchors.centerIn: parent
            spacing: 8

            // Top vertical slider: Brush Size (always pinned)
            Slider {
                id: sizeSlider
                orientation: Qt.Vertical
                from: 1
                to: 500
                value: root.facade ? root.facade.brushSize : 24
                implicitWidth: root.minTouch
                implicitHeight: 132
                Accessible.name: qsTr("Brush Size")
                onMoved: {
                    if (root.facade) {
                        root.facade.brushSize = value
                    }
                }
            }

            // Middle square button (48dp): Play/Pause in Animation Mode, Eyedropper otherwise
            Button {
                id: middleButton
                text: root.animationMode
                      ? ((root.timelineFacade && root.timelineFacade.playing) ? qsTr("⏸") : qsTr("▶"))
                      : qsTr("◉")
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                hoverEnabled: true
                ToolTip.visible: hovered
                ToolTip.delay: 400
                ToolTip.text: root.animationMode ? qsTr("Play / Pause (Space)") : qsTr("Eyedropper")
                Accessible.name: root.animationMode ? qsTr("Play or Pause") : qsTr("Eyedropper")
                onClicked: {
                    if (root.animationMode && root.timelineFacade) {
                        root.timelineFacade.togglePlay()
                    } else if (root.facade) {
                        root.facade.triggerEyedropper()
                    }
                }
                background: Rectangle {
                    radius: 12
                    color: middleButton.pressed ? "#444DA3FF" : (middleButton.hovered ? "#33FFFFFF" : (root.animationMode ? "#384DA3FF" : "#26FFFFFF"))
                    border.width: 1
                    border.color: root.colorHairline
                }
                contentItem: Label {
                    text: middleButton.text
                    color: root.colorTextPrimary
                    font.pixelSize: 18
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // Bottom vertical slider: Brush Opacity (always pinned)
            Slider {
                id: opacitySlider
                orientation: Qt.Vertical
                from: 0.0
                to: 1.0
                stepSize: 0.01
                value: root.facade ? root.facade.brushOpacity : 1.0
                implicitWidth: root.minTouch
                implicitHeight: 132
                Accessible.name: qsTr("Brush Opacity")
                onMoved: {
                    if (root.facade) {
                        root.facade.brushOpacity = value
                    }
                }
            }

            // Undo / Prev Frame
            Button {
                id: undoButton
                text: root.animationMode ? qsTr("⏮") : qsTr("↶")
                enabled: root.animationMode ? (root.timelineFacade !== null) : (root.facade ? root.facade.canUndo : false)
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                hoverEnabled: true
                ToolTip.visible: hovered
                ToolTip.delay: 400
                ToolTip.text: root.animationMode ? qsTr("Previous Frame") : qsTr("Undo (Ctrl+Z)")
                Accessible.name: root.animationMode ? qsTr("Previous Frame") : qsTr("Undo")
                onClicked: {
                    if (root.animationMode && root.timelineFacade) {
                        root.timelineFacade.prevFrame()
                    } else if (root.facade) {
                        root.facade.undo()
                    }
                }
                background: Rectangle {
                    radius: 12
                    color: undoButton.pressed ? "#444DA3FF" : (undoButton.hovered ? "#1AFFFFFF" : "transparent")
                }
                contentItem: Label {
                    text: undoButton.text
                    color: undoButton.enabled ? root.colorTextPrimary : "#626470"
                    font.pixelSize: root.animationMode ? 16 : 20
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // Redo / Next Frame
            Button {
                id: redoButton
                text: root.animationMode ? qsTr("⏭") : qsTr("↷")
                enabled: root.animationMode ? (root.timelineFacade !== null) : (root.facade ? root.facade.canRedo : false)
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                hoverEnabled: true
                ToolTip.visible: hovered
                ToolTip.delay: 400
                ToolTip.text: root.animationMode ? qsTr("Next Frame") : qsTr("Redo (Ctrl+Shift+Z)")
                Accessible.name: root.animationMode ? qsTr("Next Frame") : qsTr("Redo")
                onClicked: {
                    if (root.animationMode && root.timelineFacade) {
                        root.timelineFacade.nextFrame()
                    } else if (root.facade) {
                        root.facade.redo()
                    }
                }
                background: Rectangle {
                    radius: 12
                    color: redoButton.pressed ? "#444DA3FF" : (redoButton.hovered ? "#1AFFFFFF" : "transparent")
                }
                contentItem: Label {
                    text: redoButton.text
                    color: redoButton.enabled ? root.colorTextPrimary : "#626470"
                    font.pixelSize: root.animationMode ? 16 : 20
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    // Live numeric badge shown only while dragging Brush Size
    Rectangle {
        visible: sizeSlider.pressed
        width: 68
        height: 36
        radius: 10
        color: "#E61C1C22"
        border.width: 1
        border.color: root.colorHairline
        anchors.top: chromePanel.top
        anchors.topMargin: 28
        anchors.left: root.alignRight ? undefined : chromePanel.right
        anchors.right: root.alignRight ? chromePanel.left : undefined
        anchors.margins: 12

        Label {
            anchors.centerIn: parent
            text: Math.round(sizeSlider.value) + " px"
            color: root.colorTextPrimary
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }

    // Live numeric badge shown only while dragging Brush Opacity
    Rectangle {
        visible: opacitySlider.pressed
        width: 68
        height: 36
        radius: 10
        color: "#E61C1C22"
        border.width: 1
        border.color: root.colorHairline
        anchors.verticalCenter: chromePanel.verticalCenter
        anchors.verticalCenterOffset: 68
        anchors.left: root.alignRight ? undefined : chromePanel.right
        anchors.right: root.alignRight ? chromePanel.left : undefined
        anchors.margins: 12

        Label {
            anchors.centerIn: parent
            text: Math.round(opacitySlider.value * 100) + "%"
            color: root.colorTextPrimary
            font.pixelSize: 12
            font.weight: Font.Medium
        }
    }
}
