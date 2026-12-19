/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * iOS-grade Slider: slim rounded track, accent fill, wide pill thumb
 * (horizontal bar on vertical sliders — never a fat circle).
 * Drop-in for Slider: keeps from/to/value/stepSize/orientation semantics.
 */
Slider {
    id: control

    property int trackWidth: 10
    property color trackColor: "#3A3A3C"
    property color fillColor: "#0A84FF"
    property color thumbColor: "#E5E5EA"
    readonly property real pillMajor: 28
    readonly property real pillMinor: 12

    implicitWidth: horizontal ? 180 : Math.max(44, trackWidth + 34)
    implicitHeight: horizontal ? Math.max(32, trackWidth + 22) : 132

    background: Rectangle {
        x: control.vertical ? (control.width - width) / 2 : control.leftPadding
        y: control.vertical ? control.topPadding : (control.height - height) / 2
        width: control.vertical ? control.trackWidth : control.availableWidth
        height: control.vertical ? control.availableHeight : control.trackWidth
        radius: control.trackWidth / 2
        color: control.trackColor

        // Progress fill anchored to the value end (bottom for vertical, left for horizontal)
        Rectangle {
            width: control.vertical ? parent.width : Math.max(parent.height, parent.width * control.position)
            height: control.vertical ? Math.max(parent.width, parent.height * control.position) : parent.height
            x: 0
            y: control.vertical ? parent.height - height : 0
            radius: control.trackWidth / 2
            color: control.fillColor
            opacity: 0.92
        }
    }

    handle: Rectangle {
        readonly property real major: control.pillMajor
        readonly property real minor: control.pillMinor
        width: control.vertical ? major : minor
        height: control.vertical ? minor : major
        x: control.vertical
           ? control.leftPadding + (control.availableWidth - width) / 2
           : control.leftPadding + control.visualPosition * (control.availableWidth - width)
        y: control.vertical
           ? control.topPadding + control.visualPosition * (control.availableHeight - height)
           : control.topPadding + (control.availableHeight - height) / 2
        radius: control.pillMinor / 2
        color: control.thumbColor
        scale: control.pressed ? 1.10 : (control.hovered ? 1.04 : 1.0)
        Behavior on scale { SpringAnimation { spring: 3.4; damping: 0.72; mass: 0.6 } }
    }
}
