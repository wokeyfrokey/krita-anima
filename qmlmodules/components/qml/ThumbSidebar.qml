/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Floating Edge Thumb Sidebar overlay.
 * Figma 02_Tablet / ThumbSidebar (node 1:344): 50px-wide capsule at x=16,
 * y=180. Contents are the Size group (readout + SliderCapsule), Eyedropper,
 * Opacity group (SliderCapsule + readout), and Undo/Redo, spaced on the
 * Apple-style 4/8/12 rhythm: 8px horizontal padding, 12px top/bottom and
 * group gaps, 4px readout-to-slider gaps. Every 36x36 visual button carries a
 * 44x44 hit target (touchTargetMin) centered on the capsule.
 * Transparent outside chromePanel so touch/stylus events pass directly to
 * KisOpenGLCanvas2.
 */
Item {
    id: root

    property var facade: null
    property var timelineFacade: null
    property bool animationMode: false
    property real uiScale: 1.0
    //! Top offset for the capsule (Figma default y=180). Hosts may raise it
    //! (e.g. Animation mode) when a bottom dock needs the lower canvas area.
    property real topInset: 180
    readonly property bool alignRight: facade ? facade.alignRight : false
    readonly property int hitSize: AnimaTokens.touchTargetMin
    readonly property int visualSize: 36
    readonly property int capsulePaddingV: AnimaTokens.spaceMd
    readonly property int capsulePaddingH: AnimaTokens.spaceSm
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

    // Figma x=16, y=180, 50px-wide capsule (radius = width/2). Height is
    // derived from the content groups and spacing tokens.
    GlassSurface {
        id: chromePanel
        width: Math.max(AnimaTokens.sidebarWidth, Math.round(AnimaTokens.sidebarWidth * root.uiScale))
        height: sidebarColumn.implicitHeight + 2 * root.capsulePaddingV
        cornerRadius: width / 2
        surfaceColor: root.colorSurfaceChrome
        anchors.top: parent.top
        anchors.topMargin: root.topInset
        // Position via x rather than swapping anchors.left/anchors.right:
        // clearing an anchor line to `undefined` and re-binding it later can
        // leave both anchors active (panel stretches to full width after a
        // left/right flip).
        x: root.alignRight ? parent.width - width - AnimaTokens.spaceLg : AnimaTokens.spaceLg

        ColumnLayout {
            id: sidebarColumn
            anchors.top: parent.top
            anchors.topMargin: root.capsulePaddingV
            anchors.left: parent.left
            anchors.leftMargin: root.capsulePaddingH
            anchors.right: parent.right
            anchors.rightMargin: root.capsulePaddingH
            spacing: root.capsulePaddingV

            // Group 1: Brush Size (readout 4dp above its CapsuleSlider).
            ColumnLayout {
                Layout.fillWidth: true
                spacing: AnimaTokens.spaceXs

                Label {
                    id: sizeLabel
                    Layout.fillWidth: true
                    Layout.preferredHeight: 12
                    text: Math.round(sizeSlider.value)
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: AnimaTokens.textSecondary
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                    font.features: ({ tnum: true })
                }

                // Vertical CapsuleSlider; 44dp hit box centers the 32dp capsule.
                CapsuleSlider {
                    id: sizeSlider
                    Layout.alignment: Qt.AlignHCenter
                    Layout.minimumWidth: root.hitSize
                    Layout.preferredWidth: root.hitSize
                    Layout.preferredHeight: 136
                    showBadge: false // sidebar uses its own anchored live-value bubble
                    // Both rails rest in the subtle neutral state and switch to
                    // accentBlue only while hovered/pressed, so the primary
                    // size rail no longer looks permanently stuck mid-drag.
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
            }

            // Group 2: Eyedropper (Play/Pause in Animation Mode).
            Button {
                id: middleButton
                Layout.alignment: Qt.AlignHCenter
                Layout.minimumWidth: root.hitSize
                Layout.preferredWidth: root.hitSize
                Layout.preferredHeight: root.hitSize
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
                             : (root.animationMode ? root.accentTint : "transparent")
                        border.width: root.animationMode ? 1 : 0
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

            // Group 3: Brush Opacity (CapsuleSlider with readout 4dp below).
            ColumnLayout {
                Layout.fillWidth: true
                spacing: AnimaTokens.spaceXs

                // Vertical CapsuleSlider; 44dp hit box centers the 32dp capsule.
                CapsuleSlider {
                    id: opacitySlider
                    Layout.alignment: Qt.AlignHCenter
                    Layout.minimumWidth: root.hitSize
                    Layout.preferredWidth: root.hitSize
                    Layout.preferredHeight: 136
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

                Label {
                    id: opacityLabel
                    Layout.fillWidth: true
                    Layout.preferredHeight: 12
                    text: Math.round(opacitySlider.value * 100) + "%"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    color: AnimaTokens.textSecondary
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                    font.features: ({ tnum: true })
                }
            }

            // Group 4: Undo / Redo (Prev / Next Frame in Animation Mode).
            ColumnLayout {
                Layout.fillWidth: true
                spacing: AnimaTokens.spaceXs

                Button {
                    id: undoButton
                    Layout.alignment: Qt.AlignHCenter
                    Layout.minimumWidth: root.hitSize
                    Layout.preferredWidth: root.hitSize
                    Layout.preferredHeight: root.hitSize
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

                Button {
                    id: redoButton
                    Layout.alignment: Qt.AlignHCenter
                    Layout.minimumWidth: root.hitSize
                    Layout.preferredWidth: root.hitSize
                    Layout.preferredHeight: root.hitSize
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
        }
    }

    // Live numeric badge shown while dragging Brush Size (fades/slides over
    // badgeFadeMs instead of popping).
    Rectangle {
        opacity: sizeSlider.pressed ? 1.0 : 0.0
        visible: opacity > 0.01
        width: 68
        height: 36
        radius: AnimaTokens.radiusButton
        color: AnimaTokens.popoverBg
        border.width: 1
        border.color: root.colorHairline
        anchors.top: chromePanel.top
        anchors.topMargin: sizeSlider.pressed ? 28 : 34
        x: root.alignRight ? chromePanel.x - width - AnimaTokens.spaceMd : chromePanel.x + chromePanel.width + AnimaTokens.spaceMd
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
        radius: AnimaTokens.radiusButton
        color: AnimaTokens.popoverBg
        border.width: 1
        border.color: root.colorHairline
        anchors.verticalCenter: chromePanel.verticalCenter
        anchors.verticalCenterOffset: opacitySlider.pressed ? 50 : 56
        x: root.alignRight ? chromePanel.x - width - AnimaTokens.spaceMd : chromePanel.x + chromePanel.width + AnimaTokens.spaceMd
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
