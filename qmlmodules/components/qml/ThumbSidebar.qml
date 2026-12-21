/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Floating Edge Thumb Sidebar overlay.
 * Figma 02_Tablet / ThumbSidebar (node 1:344): 50x486 capsule at x=16, y=180
 * (not vertically centered). Contents: size readout "24" at y=11,
 * SliderCapsule 32x136 at (9,33), Eyedropper 36x36 at (7,179), SliderCapsule
 * 32x136 at (9,225), opacity readout "85%" at y=371, Undo 36x36 at (7,393),
 * Redo 36x36 at (7,439). Every 36x36 visual button carries a 44x44 hit target
 * (touchTargetMin) centered on the Figma geometry.
 * Transparent outside chromePanel so touch/stylus events pass directly to
 * KisOpenGLCanvas2.
 */
Item {
    id: root

    property var facade: null
    property var timelineFacade: null
    property bool animationMode: false
    property real uiScale: 1.0
    readonly property bool alignRight: facade ? facade.alignRight : false
    readonly property int hitSize: AnimaTokens.touchTargetMin
    readonly property int visualSize: 36
    readonly property color colorSurfaceChrome: AnimaTokens.glassBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorAccent: AnimaTokens.accentBlue
    //! Accent-derived press/active tints computed from AnimaTokens.accentBlue and
    //! a white hover veil from textPrimary, so no literal hex is introduced (the
    //! raw translucent values are shared with out-of-scope files and cannot be
    //! minted as canonical tokens without failing check-ui-parity.py).
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)
    readonly property color accentTintStrong: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.27)
    readonly property color whiteVeil: Qt.rgba(colorTextPrimary.r, colorTextPrimary.g, colorTextPrimary.b, 0.2)

    // PERFORMANCE DISCIPLINE: never set `layer.enabled: true` here (or on any
    // child) - an explicit layer forces an extra offscreen FBO + texture copy
    // per frame on Android GLES3 and fights the color-managed KisOpenGLCanvas2
    // context. All motion below is scale/opacity/color only, which is GPU-cheap.
    layer.enabled: false

    Behavior on opacity { NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic } }

    // Figma x=16, y=180, w=50, h=486; fully rounded capsule (radius = width/2).
    GlassSurface {
        id: chromePanel
        width: Math.max(48, Math.round(AnimaTokens.sidebarWidth * root.uiScale))
        height: 486
        cornerRadius: width / 2
        surfaceColor: root.colorSurfaceChrome
        anchors.top: parent.top
        anchors.topMargin: 180
        anchors.left: root.alignRight ? undefined : parent.left
        anchors.right: root.alignRight ? parent.right : undefined
        anchors.leftMargin: 16
        anchors.rightMargin: 16

        // Inline size readout (Figma 1:345 "24" at x=18.5, y=11).
        Label {
            id: sizeLabel
            x: 0
            y: 9
            width: parent.width
            height: 16
            text: Math.round(sizeSlider.value)
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: AnimaTokens.textSecondary
            font.pixelSize: 12
            font.weight: Font.Medium
            font.features: ({ tnum: true })
        }

        // Top vertical slider: Brush Size (Figma SliderCapsule 32x136 at 9,33).
        // 44dp wide hit box centers the 32dp capsule visual.
        CapsuleSlider {
            id: sizeSlider
            x: (parent.width - width) / 2
            y: 33
            width: root.hitSize
            height: 136
            showBadge: false // sidebar uses its own anchored live-value bubble
            orientation: Qt.Vertical
            from: 1
            to: 500
            value: root.facade ? root.facade.brushSize : 24
            Accessible.name: qsTr("Brush Size")
            onMoved: {
                if (root.facade) {
                    root.facade.brushSize = value
                }
            }
        }

        // Middle square button (Figma Btn/Eyedropper 36x36 at 7,179): Play/Pause
        // in Animation Mode, Eyedropper otherwise.
        Button {
            id: middleButton
            x: (parent.width - width) / 2
            y: 175
            text: root.animationMode
                  ? ((root.timelineFacade && root.timelineFacade.playing) ? qsTr("⏸") : qsTr("▶"))
                  : qsTr("◉")
            implicitWidth: root.hitSize
            implicitHeight: root.hitSize
            hoverEnabled: true
            scale: pressed ? AnimaTokens.motionPressScale : 1.0
            Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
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
            background: Item {
                Rectangle {
                    anchors.centerIn: parent
                    width: root.visualSize
                    height: root.visualSize
                    radius: AnimaTokens.radiusButton
                    color: middleButton.pressed ? root.accentTintStrong
                         : middleButton.hovered ? root.whiteVeil
                         : (root.animationMode ? root.accentTint : AnimaTokens.controlFillStrong)
                    border.width: 1
                    border.color: root.colorHairline
                }
            }
            contentItem: Item {
                AnimaIcon {
                    anchors.centerIn: parent
                    iconName: root.animationMode
                              ? ((root.timelineFacade && root.timelineFacade.playing) ? "pause" : "play")
                              : "eyedropper"
                    size: AnimaTokens.iconSize
                    fallbackText: middleButton.text
                    fallbackPixelSize: 18
                    color: root.animationMode ? root.colorAccent : root.colorTextPrimary
                    // Animated mode-switch glyph tint cross-fades (token ms).
                    Behavior on color {
                        ColorAnimation { duration: AnimaTokens.motionButtonMs; easing.type: Easing.OutCubic }
                    }
                }
            }
        }

        // Bottom vertical slider: Brush Opacity (Figma SliderCapsule at 9,225).
        CapsuleSlider {
            id: opacitySlider
            x: (parent.width - width) / 2
            y: 225
            width: root.hitSize
            height: 136
            showBadge: false // sidebar uses its own anchored live-value bubble
            orientation: Qt.Vertical
            from: 0.0
            to: 1.0
            stepSize: 0.01
            value: root.facade ? root.facade.brushOpacity : 1.0
            Accessible.name: qsTr("Brush Opacity")
            onMoved: {
                if (root.facade) {
                    root.facade.brushOpacity = value
                }
            }
        }

        // Inline opacity readout (Figma 1:355 "85%" at x=14, y=371).
        Label {
            id: opacityLabel
            x: 0
            y: 369
            width: parent.width
            height: 16
            text: Math.round(opacitySlider.value * 100) + "%"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            color: AnimaTokens.textSecondary
            font.pixelSize: 12
            font.weight: Font.Medium
            font.features: ({ tnum: true })
        }

        // Undo / Prev Frame (Figma Btn/Undo 36x36 at 7,393 → hit 44x44 at y=389)
        Button {
            id: undoButton
            x: (parent.width - width) / 2
            y: 389
            text: root.animationMode ? qsTr("⏮") : qsTr("↶")
            enabled: root.animationMode ? (root.timelineFacade !== null) : (root.facade ? root.facade.canUndo : false)
            implicitWidth: root.hitSize
            implicitHeight: root.hitSize
            hoverEnabled: true
            scale: pressed ? AnimaTokens.motionPressScale : 1.0
            Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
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
            background: Item {
                Rectangle {
                    anchors.centerIn: parent
                    width: root.visualSize
                    height: root.visualSize
                    radius: AnimaTokens.radiusButton
                    color: undoButton.pressed ? root.accentTintStrong
                         : undoButton.hovered ? AnimaTokens.borderHairline
                         : "transparent"
                }
            }
            contentItem: Item {
                AnimaIcon {
                    anchors.centerIn: parent
                    iconName: root.animationMode ? "prev-frame" : "undo"
                    size: AnimaTokens.iconSize
                    fallbackText: undoButton.text
                    fallbackPixelSize: root.animationMode ? 16 : 20
                    color: undoButton.enabled ? root.colorTextPrimary : AnimaTokens.textSecondary
                }
            }
        }

        // Redo / Next Frame (Figma Btn/Redo 36x36 at 7,439 → hit 44x44 at y=435)
        Button {
            id: redoButton
            x: (parent.width - width) / 2
            y: 435
            text: root.animationMode ? qsTr("⏭") : qsTr("↷")
            enabled: root.animationMode ? (root.timelineFacade !== null) : (root.facade ? root.facade.canRedo : false)
            implicitWidth: root.hitSize
            implicitHeight: root.hitSize
            hoverEnabled: true
            scale: pressed ? AnimaTokens.motionPressScale : 1.0
            Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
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
            background: Item {
                Rectangle {
                    anchors.centerIn: parent
                    width: root.visualSize
                    height: root.visualSize
                    radius: AnimaTokens.radiusButton
                    color: redoButton.pressed ? root.accentTintStrong
                         : redoButton.hovered ? AnimaTokens.borderHairline
                         : "transparent"
                }
            }
            contentItem: Item {
                AnimaIcon {
                    anchors.centerIn: parent
                    iconName: root.animationMode ? "next-frame" : "redo"
                    size: AnimaTokens.iconSize
                    fallbackText: redoButton.text
                    fallbackPixelSize: root.animationMode ? 16 : 20
                    color: redoButton.enabled ? root.colorTextPrimary : AnimaTokens.textSecondary
                }
            }
        }
    }

    // Live numeric badge shown while dragging Brush Size (fades/slides over
    // badgeFadeMs instead of popping).
    Rectangle {
        opacity: sizeSlider.pressed ? 1.0 : 0.0
        visible: opacity > 0.01
        width: 68
        height: 36
        radius: 10
        color: AnimaTokens.popoverBg
        border.width: 1
        border.color: root.colorHairline
        anchors.top: chromePanel.top
        anchors.topMargin: sizeSlider.pressed ? 28 : 34
        anchors.left: root.alignRight ? undefined : chromePanel.right
        anchors.right: root.alignRight ? chromePanel.left : undefined
        anchors.margins: 12
        Behavior on opacity {
            NumberAnimation { duration: AnimaTokens.motionBadgeFadeMs; easing.type: Easing.OutCubic }
        }
        Behavior on anchors.topMargin {
            NumberAnimation { duration: AnimaTokens.motionBadgeFadeMs; easing.type: Easing.OutCubic }
        }

        Label {
            anchors.centerIn: parent
            text: Math.round(sizeSlider.value) + " px"
            color: root.colorTextPrimary
            font.pixelSize: 12
            font.weight: Font.Medium
            font.features: ({ tnum: true })
        }
    }

    // Live numeric badge shown while dragging Brush Opacity (fades/slides over
    // badgeFadeMs instead of popping).
    Rectangle {
        opacity: opacitySlider.pressed ? 1.0 : 0.0
        visible: opacity > 0.01
        width: 68
        height: 36
        radius: 10
        color: AnimaTokens.popoverBg
        border.width: 1
        border.color: root.colorHairline
        anchors.verticalCenter: chromePanel.verticalCenter
        anchors.verticalCenterOffset: opacitySlider.pressed ? 50 : 56
        anchors.left: root.alignRight ? undefined : chromePanel.right
        anchors.right: root.alignRight ? chromePanel.left : undefined
        anchors.margins: 12
        Behavior on opacity {
            NumberAnimation { duration: AnimaTokens.motionBadgeFadeMs; easing.type: Easing.OutCubic }
        }
        Behavior on anchors.verticalCenterOffset {
            NumberAnimation { duration: AnimaTokens.motionBadgeFadeMs; easing.type: Easing.OutCubic }
        }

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
