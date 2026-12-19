/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * AnimaGlass / CapsuleSlider — 1:1 port of Figma "SliderCapsule"
 * (xAiIHOCdzNChD6awdwaDH4 node 1:243: vertical capsule slider for Brush Size
 * & Opacity in ThumbSidebar). 32dp pill container (controlFill, 1dp hairline
 * rim that turns accentBlue while dragging) with a 24dp bottom-anchored value
 * bar (controlFillStrong resting, accentBlue active) as the sole value
 * indicator — the design has no separate thumb, so the handle is an invisible
 * >=44dp hit target carrying the floating live-value badge (badgeFadeMs fade).
 * Keeps Slider's from/to/value/stepSize/orientation API.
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

    implicitWidth: horizontal ? 180 : Math.max(AnimaTokens.touchTargetMin, AnimaTokens.sliderCapsuleWidth + 12)
    implicitHeight: horizontal ? Math.max(AnimaTokens.touchTargetMin, AnimaTokens.sliderCapsuleWidth + 12) : 140

    background: Rectangle {
        readonly property bool horiz: control.horizontal
        x: horiz ? control.leftPadding : control.leftPadding + (control.availableWidth - width) / 2
        y: horiz ? control.topPadding + (control.availableHeight - height) / 2 : control.topPadding
        width: horiz ? control.availableWidth : AnimaTokens.sliderCapsuleWidth
        height: horiz ? AnimaTokens.sliderCapsuleWidth : control.availableHeight
        radius: AnimaTokens.radiusPill
        color: AnimaTokens.controlFill
        border.width: 1
        border.color: control.pressed ? AnimaTokens.accentBlue : AnimaTokens.borderHairline
        Behavior on border.color {
            ColorAnimation { duration: AnimaTokens.motionButtonMs; easing.type: Easing.OutCubic }
        }

        // Value bar: 24dp pill anchored to the active end (bottom for
        // vertical, left for horizontal); its length is the value read-out.
        // Inset = Figma's 4dp container padding ((32 - 24) / 2).
        readonly property real inset: (AnimaTokens.sliderCapsuleWidth - AnimaTokens.sliderValueBarWidth) / 2
        Rectangle {
            width: parent.horiz ? Math.max(AnimaTokens.sliderValueBarWidth, (parent.width - 2 * parent.inset) * control.position) : AnimaTokens.sliderValueBarWidth
            height: parent.horiz ? AnimaTokens.sliderValueBarWidth : Math.max(AnimaTokens.sliderValueBarWidth, (parent.height - 2 * parent.inset) * control.position)
            x: parent.horiz ? parent.inset : (parent.width - width) / 2
            y: parent.horiz ? (parent.height - height) / 2 : parent.height - parent.inset - height
            radius: AnimaTokens.radiusPill
            color: control.pressed ? AnimaTokens.accentBlue : AnimaTokens.controlFillStrong
            Behavior on color {
                ColorAnimation { duration: AnimaTokens.motionButtonMs; easing.type: Easing.OutCubic }
            }
        }
    }

    // Invisible >=44dp touch target (the design exposes no thumb); it still
    // tracks visualPosition so the floating badge follows the value.
    handle: Rectangle {
        readonly property bool horiz: control.horizontal
        implicitWidth: AnimaTokens.touchTargetMin
        implicitHeight: AnimaTokens.touchTargetMin
        color: "transparent"
        x: horiz
           ? control.leftPadding + control.visualPosition * (control.availableWidth - width)
           : control.leftPadding + (control.availableWidth - width) / 2
        y: horiz
           ? control.topPadding + (control.availableHeight - height) / 2
           : control.topPadding + control.visualPosition * (control.availableHeight - height)

        // Floating live-value badge — fades/slides in as the drag starts and
        // back out on release (badgeFadeMs), instead of popping on/off.
        Rectangle {
            opacity: control.pressed ? 1.0 : 0.0
            visible: control.showBadge && opacity > 0.01
            anchors.right: control.horizontal ? undefined : parent.left
            anchors.bottom: control.horizontal ? parent.top : undefined
            anchors.verticalCenter: control.horizontal ? undefined : parent.verticalCenter
            anchors.horizontalCenter: control.horizontal ? parent.horizontalCenter : undefined
            anchors.rightMargin: control.pressed ? 12 : 18
            anchors.bottomMargin: control.pressed ? 12 : 18
            width: badgeLabel.implicitWidth + 14
            height: 24
            radius: 8
            color: AnimaTokens.popoverBg
            border.width: 1
            border.color: AnimaTokens.borderHairline
            Behavior on opacity {
                NumberAnimation {
                    duration: AnimaTokens.motionBadgeFadeMs
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on anchors.rightMargin {
                NumberAnimation {
                    duration: AnimaTokens.motionBadgeFadeMs
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on anchors.bottomMargin {
                NumberAnimation {
                    duration: AnimaTokens.motionBadgeFadeMs
                    easing.type: Easing.OutCubic
                }
            }

            Text {
                id: badgeLabel
                anchors.centerIn: parent
                text: control.badgeText
                color: AnimaTokens.textPrimary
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
        color: AnimaTokens.textSecondary
        font.pixelSize: 11
        font.features: ({ tnum: true })
    }
}
