/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * AnimaGlass / IosSwitch — authentic pill toggle. #3A3A3C off / #0A84FF on
 * track (42x24, radius 12) with a crisp 20px white knob that slides on a
 * 150ms OutCubic easing. Drop-in replacement for Switch; keeps text support
 * with explicit light label color (never default dark text on dark glass).
 */
Switch {
    id: control

    spacing: 10

    contentItem: Text {
        text: control.text
        visible: text.length > 0
        color: "#F2F2F7"
        font: control.font
        verticalAlignment: Text.AlignVCenter
        leftPadding: 2
    }

    indicator: Rectangle {
        implicitWidth: 42
        implicitHeight: 24
        x: control.mirrored
           ? control.leftPadding
           : control.width - width - control.rightPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        radius: 12
        color: control.checked ? "#0A84FF" : "#3A3A3C"
        border.width: control.checked ? 0 : 1
        border.color: "#22FFFFFF"
        Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }

        Rectangle {
            id: knob
            x: control.checked ? parent.width - width - 2 : 2
            y: (parent.height - height) / 2
            width: 20
            height: 20
            radius: 10
            color: "#FFFFFF"
            scale: control.pressed ? 0.92 : 1.0
            Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
            Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        }
    }
}
