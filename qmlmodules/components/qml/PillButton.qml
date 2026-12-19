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

    property color accentColor: "#0A84FF"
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
                       ? (control.flat ? "#33FFFFFF" : "#3A3A3C")
                       : control.hovered && !control.flat
                         ? "#3A3A3C"
                         : control.flat ? "transparent" : "#2C2C2E"
        border.width: !control.flat && !control.active ? 1 : 0
        border.color: "#22FFFFFF"
        Behavior on color { ColorAnimation { duration: 120; easing.type: Easing.OutCubic } }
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
            color: control.active ? "#FFFFFF" : "#F2F2F7"
        }

        Text {
            id: label
            anchors.centerIn: parent
            visible: !parent.hasIcon
            text: control.text
            color: control.active
                   ? "#FFFFFF"
                   : control.enabled ? "#F2F2F7" : "#98989D"
            font: control.font
        }
    }

    scale: pressed ? 0.96 : 1.0
    Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
}
