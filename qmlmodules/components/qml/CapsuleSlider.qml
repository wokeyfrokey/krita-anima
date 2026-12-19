/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * AnimaGlass / CapsuleSlider — tablet-grade slider, no giant white balls.
 * Slim 10dp pill track (#3A3A3C, fill #636366, #0A84FF while dragging) with a
 * wide horizontal-bar thumb (28x12 on vertical sliders, #E5E5EA resting,
 * #0A84FF dragging) and a floating live-value badge that only appears while
 * the user drags. Keeps Slider's from/to/value/stepSize/orientation API.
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
        width: horiz ? control.availableWidth : 10
        height: horiz ? 10 : control.availableHeight
        radius: 5
        color: "#3A3A3C"

        // Fill from the active end (bottom for vertical, left for horizontal).
        Rectangle {
            width: parent.horiz ? Math.max(10, parent.width * control.position) : parent.width
            height: parent.horiz ? parent.height : Math.max(10, parent.height * control.position)
            x: 0
            y: parent.horiz ? 0 : parent.height - height
            radius: 5
            color: control.pressed ? "#0A84FF" : "#636366"
            Behavior on color { ColorAnimation { duration: 120 } }
        }
    }

    handle: Rectangle {
        readonly property bool horiz: control.horizontal
        // Wide pill BAR: 28x12 on vertical sliders, 12x28 on horizontal ones.
        width: horiz ? 12 : 28
        height: horiz ? 28 : 12
        x: horiz
           ? control.leftPadding + control.visualPosition * (control.availableWidth - width)
           : control.leftPadding + (control.availableWidth - width) / 2
        y: horiz
           ? control.topPadding + (control.availableHeight - height) / 2
           : control.topPadding + control.visualPosition * (control.availableHeight - height)
        radius: 6
        color: control.pressed ? "#0A84FF" : "#E5E5EA"
        border.width: 1
        border.color: "#33000000"
        scale: control.pressed ? 1.08 : 1.0
        Behavior on color { ColorAnimation { duration: 120 } }
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }

        // Floating live-value badge — only while dragging, beside the thumb.
        Rectangle {
            visible: control.showBadge && control.pressed
            anchors.right: control.horizontal ? undefined : parent.left
            anchors.bottom: control.horizontal ? parent.top : undefined
            anchors.verticalCenter: control.horizontal ? undefined : parent.verticalCenter
            anchors.horizontalCenter: control.horizontal ? parent.horizontalCenter : undefined
            anchors.rightMargin: 12
            anchors.bottomMargin: 12
            width: badgeLabel.implicitWidth + 14
            height: 24
            radius: 8
            color: "#F01C1C1E"
            border.width: 1
            border.color: "#22FFFFFF"

            Text {
                id: badgeLabel
                anchors.centerIn: parent
                text: control.badgeText
                color: "#F2F2F7"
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
        color: "#98989D"
        font.pixelSize: 11
        font.features: ({ tnum: true })
    }
}
