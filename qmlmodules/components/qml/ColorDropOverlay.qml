/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Top-center live Color-Drop fill threshold overlay (0–100%).
 * Displayed while dragging the active color dot across the canvas to fill.
 * Never intercepts pointer events.
 */
Rectangle {
    id: root

    property bool active: false
    property real threshold: 0.5 // normalized 0.0–1.0
    property real uiScale: 1.0

    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorAccent: AnimaTokens.accentBlue

    visible: opacity > 0.01
    opacity: active ? 1.0 : 0.0
    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
    enabled: false
    width: Math.min(parent ? parent.width - 48 : 320, Math.round(320 * uiScale))
    height: Math.max(44, Math.round(48 * uiScale))
    radius: 24
    color: colorSurfacePopover
    border.width: 1
    border.color: colorHairline

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16
        spacing: 2

        RowLayout {
            Layout.fillWidth: true

            Label {
                text: qsTr("Color Drop Threshold")
                color: root.colorTextPrimary
                font.pixelSize: 11
                font.weight: Font.Medium
                Layout.fillWidth: true
            }

            Label {
                text: Math.round(Math.max(0, Math.min(1, root.threshold)) * 100) + "%"
                color: root.colorAccent
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 6
            radius: 3
            color: AnimaTokens.controlFillStrong

            Rectangle {
                height: parent.height
                width: parent.width * Math.max(0, Math.min(1, root.threshold))
                radius: 3
                color: root.colorAccent
            }
        }
    }
}
