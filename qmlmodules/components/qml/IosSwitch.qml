/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * AnimaGlass / IosSwitch — authentic pill toggle. TrackBg off / accentBlue on
 * track (42x24, radius 12) with a crisp white knob that springs across the
 * track (token spring stiffness/damping) and stretches horizontally while
 * pressed, like native mobile toggles. Drop-in replacement for Switch; keeps
 * text support with explicit light label color (never default dark text on
 * dark glass).
 */
Switch {
    id: control

    spacing: 10

    contentItem: Text {
        text: control.text
        visible: text.length > 0
        color: AnimaTokens.textPrimary
        font: control.font
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        leftPadding: 2
        // Reserve the right-anchored track + spacing so the implicit width
        // includes the indicator and long labels can never overlap the knob.
        rightPadding: text.length > 0
                     ? (control.indicator ? control.indicator.implicitWidth : 42) + control.spacing
                     : 0
    }

    indicator: Rectangle {
        implicitWidth: 42
        implicitHeight: 24
        x: control.mirrored
           ? control.leftPadding
           : control.width - width - control.rightPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        radius: 12
        color: control.checked ? AnimaTokens.accentBlue : AnimaTokens.trackBg
        border.width: control.checked ? 0 : 1
        border.color: AnimaTokens.borderHairline
        Behavior on color {
            ColorAnimation {
                duration: AnimaTokens.motionSwitchMs
                easing.type: Easing.OutCubic
            }
        }

        Rectangle {
            id: knob
            x: control.checked ? parent.width - width - 2 : 2
            y: (parent.height - height) / 2
            //! Horizontal stretch/squish: elongates while the finger is down.
            width: control.pressed ? 24 : 20
            height: 20
            radius: height / 2
            color: AnimaTokens.handleResting
            Behavior on x {
                SpringAnimation {
                    spring: AnimaTokens.motionSpringStiffness
                    damping: AnimaTokens.motionSpringDamping
                    epsilon: 0.001
                }
            }
            Behavior on width {
                SpringAnimation {
                    spring: AnimaTokens.motionSpringStiffness
                    damping: AnimaTokens.motionSpringDamping
                    epsilon: 0.01
                }
            }
        }
    }
}
