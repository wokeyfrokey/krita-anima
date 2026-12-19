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
    readonly property color colorSurfaceChrome: "#D81C1C1E"
    readonly property color colorHairline: "#22FFFFFF"
    readonly property color colorTextPrimary: "#F2F2F7"
    readonly property color colorAccent: "#0A84FF"

    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

    Rectangle {
        id: chromePanel
        width: Math.max(48, Math.round(52 * root.uiScale))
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

        // Top inner specular rim (frosted acrylic highlight).
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 1
            anchors.topMargin: 1.5
            height: parent.height / 2
            radius: parent.radius - 1
            color: "transparent"
            border.width: 1
            border.color: "#24FFFFFF"
        }

        ColumnLayout {
            id: layout
            anchors.centerIn: parent
            spacing: 8

            // Top vertical slider: Brush Size (always pinned)
            AnimaSlider {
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
                scale: pressed ? 0.93 : 1.0
                Behavior on scale { SpringAnimation { spring: 3.4; damping: 0.75; mass: 0.6 } }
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
                    color: middleButton.pressed ? "#440A84FF" : (middleButton.hovered ? "#33FFFFFF" : (root.animationMode ? "#380A84FF" : "#26FFFFFF"))
                    border.width: 1
                    border.color: root.colorHairline
                }
                contentItem: AnimaIcon {
                    iconName: root.animationMode
                              ? ((root.timelineFacade && root.timelineFacade.playing) ? "pause" : "play")
                              : "eyedropper"
                    size: Math.max(20, Math.round(24 * root.uiScale))
                    fallbackText: middleButton.text
                    fallbackPixelSize: 18
                    color: root.colorTextPrimary
                }
            }

            // Bottom vertical slider: Brush Opacity (always pinned)
            AnimaSlider {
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
                scale: pressed ? 0.93 : 1.0
                Behavior on scale { SpringAnimation { spring: 3.4; damping: 0.75; mass: 0.6 } }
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
                    color: undoButton.pressed ? "#440A84FF" : (undoButton.hovered ? "#22FFFFFF" : "transparent")
                }
                contentItem: AnimaIcon {
                    iconName: root.animationMode ? "prev-frame" : "undo"
                    size: Math.max(20, Math.round(24 * root.uiScale))
                    fallbackText: undoButton.text
                    fallbackPixelSize: root.animationMode ? 16 : 20
                    color: undoButton.enabled ? root.colorTextPrimary : "#98989D"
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
                scale: pressed ? 0.93 : 1.0
                Behavior on scale { SpringAnimation { spring: 3.4; damping: 0.75; mass: 0.6 } }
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
                    color: redoButton.pressed ? "#440A84FF" : (redoButton.hovered ? "#22FFFFFF" : "transparent")
                }
                contentItem: AnimaIcon {
                    iconName: root.animationMode ? "next-frame" : "redo"
                    size: Math.max(20, Math.round(24 * root.uiScale))
                    fallbackText: redoButton.text
                    fallbackPixelSize: root.animationMode ? 16 : 20
                    color: redoButton.enabled ? root.colorTextPrimary : "#98989D"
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
        color: "#F0242426"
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
            font.features: ({ tnum: true })
        }
    }

    // Live numeric badge shown only while dragging Brush Opacity
    Rectangle {
        visible: opacitySlider.pressed
        width: 68
        height: 36
        radius: 10
        color: "#F0242426"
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
            font.features: ({ tnum: true })
        }
    }
}
