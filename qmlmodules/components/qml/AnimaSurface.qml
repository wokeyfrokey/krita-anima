/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Effects

/**
 * Frosted elevated surface for popovers, drawers and floating chrome:
 * translucent fill, 1dp hairline rim, 14% white top inner specular highlight,
 * and a soft ambient shadow rendered via MultiEffect (which draws the hidden
 * source item plus its shadow). Replaces plain
 * `background: Rectangle { ... }` blocks so surfaces read as dark glass
 * instead of flat plastic.
 */
Item {
    id: surface

    property alias radius: panel.radius
    property color color: "#F0242426"
    property bool shadow: true
    property bool rim: true
    property bool hairline: true

    implicitWidth: 100
    implicitHeight: 100

    // Ambient drop shadow. MultiEffect renders the (hidden) source panel and,
    // when shadowEnabled, a blurred copy offset behind it.
    MultiEffect {
        anchors.fill: parent
        visible: surface.shadow
        source: panel
        shadowEnabled: true
        shadowColor: "#73000000"
        shadowBlur: 0.6
        shadowVerticalOffset: 5
        shadowHorizontalOffset: 0
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        // When shadowed, MultiEffect paints this hidden source; otherwise it
        // draws itself directly.
        visible: !surface.shadow
        radius: 18
        color: surface.color
        border.width: surface.hairline ? 1 : 0
        border.color: "#22FFFFFF"

        // Top inner specular rim: the whisper-thin acrylic highlight that
        // makes dark glass read as real frosted acrylic, not gray plastic.
        Rectangle {
            visible: surface.rim
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 1
            anchors.topMargin: 1.5
            height: Math.min(parent.height / 2, parent.radius)
            radius: parent.radius
            color: "transparent"
            border.width: 1
            border.color: "#24FFFFFF"
        }
    }
}
