/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * iOS pill Switch: #3A3A3C off / #0A84FF on track with a white knob that
 * slides on spring physics. Drop-in replacement for Switch (text support
 * unchanged; indicator keeps default contentItem layout on the left).
 */
Switch {
    id: control

    spacing: 10

    indicator: Rectangle {
        implicitWidth: 42
        implicitHeight: 24
        x: control.width - width - control.rightPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        radius: 12
        color: control.checked ? "#0A84FF" : "#3A3A3C"
        border.width: 1
        border.color: control.checked ? "#00000000" : "#22FFFFFF"
        Behavior on color { ColorAnimation { duration: 150; easing.type: Easing.OutCubic } }

        Rectangle {
            x: control.checked ? parent.width - width - 2 : 2
            y: (parent.height - height) / 2
            width: 20
            height: 20
            radius: 10
            color: "#FFFFFF"
            scale: control.pressed ? 0.92 : 1.0
            Behavior on x { SpringAnimation { spring: 3.2; damping: 0.75; mass: 0.5 } }
            Behavior on scale { SpringAnimation { spring: 3.6; damping: 0.7 } }
        }
    }
}
