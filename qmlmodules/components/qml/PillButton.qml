/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T

/**
 * AnimaGlass / PillButton — fully custom button, zero default Qt chrome.
 * >= 44x44 hit target (compact mode shrinks only the visual, never the hit
 * box). Active state = solid accent fill + white content; inactive = matte
 * pill (#2C2C2E) or transparent when flat. Icons go through AnimaIcon so a
 * dropped SVG in icons/ replaces the fallback text with no edits.
 */
T.AbstractButton {
    id: control

    property color accentColor: AnimaTokens.accentBlue
    property bool active: false
    //! Smaller visual pill; touch target stays >= 44.
    property bool compact: false
    //! Transparent resting background (press/hover feedback only).
    property bool flat: false
    //! AnimaIcon plumbing.
    property string iconName: ""
    property string fallbackText: ""
    property real iconSize: compact ? 20 : 22

    font.pixelSize: compact ? 13 : 14
    font.weight: Font.Medium

    implicitWidth: Math.max(compact ? 44 : 56,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(44, implicitContentHeight + topPadding + bottomPadding)

    padding: compact ? 6 : 10
    spacing: 6

    background: Rectangle {
        radius: height / 2
        color: !control.enabled
                   ? (control.flat ? "transparent" : "#1AFFFFFF")
                   : control.active
                     ? control.accentColor
                     : control.pressed
                       ? (control.flat ? "#33FFFFFF" : AnimaTokens.trackBg)
                       : control.hovered && !control.flat
                         ? AnimaTokens.trackBg
                         : control.flat ? "transparent" : "#2C2C2E"
        border.width: !control.flat && !control.active ? 1 : 0
        border.color: AnimaTokens.borderHairline
        Behavior on color {
            ColorAnimation {
                duration: AnimaTokens.motionButtonMs
                easing.type: Easing.OutCubic
            }
        }
        Behavior on border.color {
            ColorAnimation {
                duration: AnimaTokens.motionButtonMs
                easing.type: Easing.OutCubic
            }
        }
    }

    contentItem: Item {
        implicitWidth: hasIcon ? icon.implicitWidth : label.implicitWidth
        implicitHeight: hasIcon ? icon.implicitHeight : label.implicitHeight
        readonly property bool hasIcon: control.iconName.length > 0

        AnimaIcon {
            id: icon
            anchors.centerIn: parent
            visible: parent.hasIcon
            iconName: control.iconName
            fallbackText: control.fallbackText.length > 0 ? control.fallbackText : control.text
            fallbackPixelSize: control.compact ? 13 : 14
            size: control.iconSize
            color: control.active ? "#FFFFFF" : AnimaTokens.textPrimary
            Behavior on color {
                ColorAnimation {
                    duration: AnimaTokens.motionButtonMs
                    easing.type: Easing.OutCubic
                }
            }
        }

        Text {
            id: label
            anchors.centerIn: parent
            visible: !parent.hasIcon
            text: control.text
            color: control.active
                   ? "#FFFFFF"
                   : control.enabled ? AnimaTokens.textPrimary : AnimaTokens.textSecondary
            font: control.font
            Behavior on color {
                ColorAnimation {
                    duration: AnimaTokens.motionButtonMs
                    easing.type: Easing.OutCubic
                }
            }
        }
    }

    // Tactile spring press: compresses to the token press-scale and springs
    // back on release (GPU transform only — no extra FBOs, no shaders).
    scale: pressed ? AnimaTokens.motionPressScale : 1.0
    Behavior on scale {
        SpringAnimation {
            spring: AnimaTokens.motionSpringStiffness
            damping: AnimaTokens.motionSpringDamping
            epsilon: 0.001
        }
    }
}
