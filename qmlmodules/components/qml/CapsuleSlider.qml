/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * AnimaGlass / CapsuleSlider — tablet-grade slider, no giant white balls.
 * Slim 10dp pill track (trackBg, fill sliderFill, accentBlue while dragging)
 * with a wide horizontal-bar thumb (28x12 on vertical sliders, handleResting
 * resting, accentBlue dragging) that springs on press and a floating
 * live-value badge that fades/slides in over badgeFadeMs while dragging.
 * Keeps Slider's from/to/value/stepSize/orientation API.
 */
Slider {
    id: control

    orientation: Qt.Vertical
    property string label: ""
    property string unit: ""
    property int badgeDecimals: 0
    property bool showBadge: true

    readonly property string badgeText: (badgeDecimals > 0
        ? value.toFixed(badgeDecimals)
        : Math.round(value).toString()) + unit

    implicitWidth: horizontal ? 180 : Math.max(44, 10 + 34)
    implicitHeight: horizontal ? Math.max(44, 10 + 22) : 140

    background: Rectangle {
        readonly property bool horiz: control.horizontal
        x: horiz ? control.leftPadding : control.leftPadding + (control.availableWidth - width) / 2
        y: horiz ? control.topPadding + (control.availableHeight - height) / 2 : control.topPadding
        width: horiz ? control.availableWidth : AnimaTokens.sliderTrackWidth
        height: horiz ? AnimaTokens.sliderTrackWidth : control.availableHeight
        radius: AnimaTokens.radiusSliderTrack
        color: AnimaTokens.trackBg

        // Fill from the active end (bottom for vertical, left for horizontal).
        Rectangle {
            width: parent.horiz ? Math.max(AnimaTokens.sliderTrackWidth, parent.width * control.position) : parent.width
            height: parent.horiz ? parent.height : Math.max(AnimaTokens.sliderTrackWidth, parent.height * control.position)
            x: 0
            y: parent.horiz ? 0 : parent.height - height
            radius: AnimaTokens.radiusSliderTrack
            color: control.pressed ? AnimaTokens.accentBlue : AnimaTokens.sliderFill
            Behavior on color {
                ColorAnimation { duration: AnimaTokens.motionButtonMs; easing.type: Easing.OutCubic }
            }
        }
    }

    handle: Rectangle {
        readonly property bool horiz: control.horizontal
        // Wide pill BAR: 28x12 on vertical sliders, 12x28 on horizontal ones.
        width: horiz ? AnimaTokens.sliderHandleHeight : AnimaTokens.sliderHandleWidth
        height: horiz ? AnimaTokens.sliderHandleWidth : AnimaTokens.sliderHandleHeight
        x: horiz
           ? control.leftPadding + control.visualPosition * (control.availableWidth - width)
           : control.leftPadding + (control.availableWidth - width) / 2
        y: horiz
           ? control.topPadding + (control.availableHeight - height) / 2
           : control.topPadding + control.visualPosition * (control.availableHeight - height)
        radius: AnimaTokens.radiusSliderHandle
        color: control.pressed ? AnimaTokens.accentBlue : AnimaTokens.handleResting
        border.width: 1
        border.color: "#33000000"
        scale: control.pressed ? 1.08 : 1.0
        Behavior on color {
            ColorAnimation { duration: AnimaTokens.motionButtonMs; easing.type: Easing.OutCubic }
        }
        Behavior on scale {
            SpringAnimation {
                spring: AnimaTokens.motionSpringStiffness
                damping: AnimaTokens.motionSpringDamping
                epsilon: 0.001
            }
        }

        // Floating live-value badge — fades/slides in as the drag starts and
        // back out on release (badgeFadeMs), instead of popping on/off.
        Rectangle {
            opacity: control.pressed ? 1.0 : 0.0
            visible: control.showBadge && opacity > 0.01
            anchors.right: control.horizontal ? undefined : parent.left
            anchors.bottom: control.horizontal ? parent.top : undefined
            anchors.verticalCenter: control.horizontal ? undefined : parent.verticalCenter
            anchors.horizontalCenter: control.horizontal ? parent.horizontalCenter : undefined
            anchors.rightMargin: control.pressed ? 12 : 18
            anchors.bottomMargin: control.pressed ? 12 : 18
            width: badgeLabel.implicitWidth + 14
            height: 24
            radius: 8
            color: AnimaTokens.popoverBg
            border.width: 1
            border.color: AnimaTokens.borderHairline
            Behavior on opacity {
                NumberAnimation {
                    duration: AnimaTokens.motionBadgeFadeMs
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on anchors.rightMargin {
                NumberAnimation {
                    duration: AnimaTokens.motionBadgeFadeMs
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on anchors.bottomMargin {
                NumberAnimation {
                    duration: AnimaTokens.motionBadgeFadeMs
                    easing.type: Easing.OutCubic
                }
            }

            Text {
                id: badgeLabel
                anchors.centerIn: parent
                text: control.badgeText
                color: AnimaTokens.textPrimary
                font.pixelSize: 12
                font.weight: Font.Medium
                font.features: ({ tnum: true })
            }
        }
    }

    Text {
        visible: control.label.length > 0
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        text: control.label
        color: AnimaTokens.textSecondary
        font.pixelSize: 11
        font.features: ({ tnum: true })
    }
}
