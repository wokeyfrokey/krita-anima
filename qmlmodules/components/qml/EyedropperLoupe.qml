/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick

/**
 * Magnified circular Eyedropper Loupe overlay for Phase 4.
 * Positioned offset above the fingertip to prevent occlusion and displays a
 * split ring comparing the newly sampled color (top) vs. previous active color (bottom).
 * Never consumes touch events.
 */
Item {
    id: root

    property var loupeFacade: null
    property real uiScale: 1.0
    readonly property real loupeSize: Math.max(84, Math.round(96 * uiScale))
    readonly property real offsetY: loupeFacade ? loupeFacade.verticalOffsetDp : 76

    visible: opacity > 0.01
    opacity: (loupeFacade && loupeFacade.active) ? 1.0 : 0.0
    Behavior on opacity { NumberAnimation { duration: 120; easing.type: Easing.OutCubic } }
    anchors.fill: parent
    enabled: false

    Item {
        id: loupeRing
        width: root.loupeSize
        height: root.loupeSize
        // Figma 07 Motion cell (4:362): scale 0.6 → 1.0 above finger, 120 ms OutBack.
        scale: (root.loupeFacade && root.loupeFacade.active) ? 1.0 : 0.6
        Behavior on scale { NumberAnimation { duration: 120; easing.type: Easing.OutBack } }
        x: Math.max(8, Math.min(root.width - width - 8, (root.loupeFacade ? root.loupeFacade.touchPoint.x : root.width / 2) - width / 2))
        y: Math.max(8, (root.loupeFacade ? root.loupeFacade.touchPoint.y : root.height / 2) - height - root.offsetY)

        // Outer subtle shadow ring
        Rectangle {
            anchors.fill: parent
            anchors.margins: -2
            radius: width / 2
            color: "transparent"
            opacity: AnimaTokens.opacityDisabled
            border.width: 2
            border.color: AnimaTokens.canvasWell
        }

        // Clipped split ring: top half = new sampled color, bottom half = previous active color
        Item {
            anchors.fill: parent
            clip: true

            Rectangle {
                width: parent.width
                height: parent.height
                radius: width / 2
                color: root.loupeFacade ? root.loupeFacade.previousColor : AnimaTokens.popoverBg
            }

            Item {
                width: parent.width
                height: parent.height / 2
                clip: true

                Rectangle {
                    width: loupeRing.width
                    height: loupeRing.height
                    radius: width / 2
                    color: root.loupeFacade ? root.loupeFacade.sampledColor : AnimaTokens.accentBlue
                }
            }
        }

        // Crisp hairline inner & outer framing rings
        Rectangle {
            anchors.fill: parent
            radius: width / 2
            color: "transparent"
            border.width: 3
            border.color: AnimaTokens.textPrimary
        }

        // Center crosshair dot
        Rectangle {
            anchors.centerIn: parent
            width: 8
            height: 8
            radius: 4
            color: "transparent"
            border.width: 1.5
            border.color: AnimaTokens.textPrimary
        }
    }
}
