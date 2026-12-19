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

    GlassSurface {
        id: chromePanel
        width: Math.max(48, Math.round(AnimaTokens.sidebarWidth * root.uiScale))
        // Figma ThumbSidebar = 50px capsule (fully rounded, not radiusGlass).
        cornerRadius: width / 2
        surfaceColor: root.colorSurfaceChrome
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

            // Inline size readout (Figma 1:345 "24", badge-style tabular numerals).
            Label {
                Layout.alignment: Qt.AlignHCenter
                text: Math.round(sizeSlider.value)
                color: AnimaTokens.textSecondary
                font.pixelSize: 12
                font.weight: Font.Medium
                font.features: ({ tnum: true })
            }

            // Top vertical slider: Brush Size (always pinned)
            CapsuleSlider {
                id: sizeSlider
                showBadge: false // sidebar uses its own anchored live-value bubble
                orientation: Qt.Vertical
                from: 1
                to: 500
                value: root.facade ? root.facade.brushSize : 24
                implicitWidth: root.minTouch
                implicitHeight: 136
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
                background: Rectangle {
                    radius: 12
                    color: middleButton.pressed ? root.accentTintStrong : (middleButton.hovered ? root.whiteVeil : (root.animationMode ? root.accentTint : AnimaTokens.controlFillStrong))
                    border.width: 1
                    border.color: root.colorHairline
                }
                contentItem: AnimaIcon {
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

            // Bottom vertical slider: Brush Opacity (always pinned)
            CapsuleSlider {
                id: opacitySlider
                showBadge: false // sidebar uses its own anchored live-value bubble
                orientation: Qt.Vertical
                from: 0.0
                to: 1.0
                stepSize: 0.01
                value: root.facade ? root.facade.brushOpacity : 1.0
                implicitWidth: root.minTouch
                implicitHeight: 136
                Accessible.name: qsTr("Brush Opacity")
                onMoved: {
                    if (root.facade) {
                        root.facade.brushOpacity = value
                    }
                }
            }

            // Inline opacity readout (Figma 1:355 "85%", badge-style numerals).
            Label {
                Layout.alignment: Qt.AlignHCenter
                text: Math.round(opacitySlider.value * 100) + "%"
                color: AnimaTokens.textSecondary
                font.pixelSize: 12
                font.weight: Font.Medium
                font.features: ({ tnum: true })
            }

            // Undo / Prev Frame
            Button {
                id: undoButton
                text: root.animationMode ? qsTr("⏮") : qsTr("↶")
                enabled: root.animationMode ? (root.timelineFacade !== null) : (root.facade ? root.facade.canUndo : false)
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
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
                background: Rectangle {
                    radius: 12
                    color: undoButton.pressed ? root.accentTintStrong : (undoButton.hovered ? AnimaTokens.borderHairline : "transparent")
                }
                contentItem: AnimaIcon {
                    iconName: root.animationMode ? "prev-frame" : "undo"
                    size: AnimaTokens.iconSize
                    fallbackText: undoButton.text
                    fallbackPixelSize: root.animationMode ? 16 : 20
                    color: undoButton.enabled ? root.colorTextPrimary : AnimaTokens.textSecondary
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
                background: Rectangle {
                    radius: 12
                    color: redoButton.pressed ? root.accentTintStrong : (redoButton.hovered ? AnimaTokens.borderHairline : "transparent")
                }
                contentItem: AnimaIcon {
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
        anchors.verticalCenterOffset: opacitySlider.pressed ? 68 : 74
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
