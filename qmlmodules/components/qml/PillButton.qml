/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Templates as T

/**
 * AnimaGlass / PillButton — fully custom button, zero default Qt chrome.
 * Backs two Figma primitives: TopBarIconButton (icon-only, radiusButton,
 * transparent resting fill) and PillTab (text, full pill, controlFill resting
 * fill). >= 44x44 hit target (compact mode shrinks only the visual, never the
 * hit box). Active state = solid accent fill + primary content; inactive =
 * matte controlFill pill or transparent when flat. Icons go through AnimaIcon
 * so a dropped SVG in icons/ replaces the fallback text with no edits.
 */
T.AbstractButton {
    id: control

    property color accentColor: AnimaTokens.accentBlue
    property bool active: false
    //! Smaller visual pill; touch target stays >= 44.
    property bool compact: false
    //! Transparent resting background (press/hover feedback only).
    property bool flat: false
    //! TopBarIconButton mode: icon-only square with radiusButton + transparent
    //! resting fill. PillTab (text) keeps the full-pill radius + controlFill.
    readonly property bool iconMode: iconName.length > 0 && text.length === 0
    //! Resting fill is transparent for flat pills and icon buttons (Figma
    //! TopBarIconButton default has no resting chrome).
    readonly property bool transparentResting: flat || iconMode
    //! AnimaIcon plumbing.
    property string iconName: ""
    property string fallbackText: ""
    //! Figma TopBarIconButton glyph box = iconSize token (20).
    property real iconSize: AnimaTokens.iconSize

    //! Figma PillTab label = 12px; compact icon buttons carry no label.
    font.pixelSize: compact ? 13 : 14
    font.weight: active ? Font.DemiBold : Font.Medium

    //! Hit box floors: >= 44 always (icon mode hugs the 40x36 Figma visual but
    //! the touch target never drops below touchTargetMin).
    implicitWidth: Math.max(iconMode ? AnimaTokens.touchTargetMin : (compact ? 44 : 56),
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(AnimaTokens.touchTargetMin,
                             implicitContentHeight + topPadding + bottomPadding)

    leftPadding: iconMode ? 0 : (compact ? 6 : 14)
    rightPadding: iconMode ? 0 : (compact ? 6 : 14)
    topPadding: iconMode ? 0 : 6
    bottomPadding: iconMode ? 0 : 6
    spacing: 6

    background: Rectangle {
        radius: control.iconMode ? AnimaTokens.radiusButton : height / 2
        color: !control.enabled
                   ? (control.transparentResting ? "transparent" : AnimaTokens.controlFill)
                   : control.active
                     ? control.accentColor
                     : control.pressed
                       ? (control.transparentResting ? AnimaTokens.controlFillStrong : AnimaTokens.trackBg)
                       : control.hovered && !control.transparentResting
                         ? AnimaTokens.trackBg
                         : control.transparentResting ? "transparent" : AnimaTokens.controlFill
        border.width: !control.transparentResting && !control.active ? 1 : 0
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
            color: AnimaTokens.textPrimary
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
                   ? AnimaTokens.textPrimary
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
