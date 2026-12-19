/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * Non-blocking top-center status pill toast for transient gesture and tool feedback
 * (e.g., "Undid Paint Stroke", "Redid Paint Stroke", "Canvas-Only Mode",
 * "Alpha Lock On", "Copied to Clipboard").
 * Batch 17: the pill chrome (glass fill + hairline rim + pill radius) is the
 * shared FloatingSurface component, mirroring Figma 01_Components node 20:16.
 */
FloatingSurface {
    id: root

    property string message: ""
    property int durationMs: 1800
    property real uiScale: 1.0

    readonly property color colorTextPrimary: AnimaTokens.textPrimary

    visible: opacity > 0.01
    opacity: 0
    enabled: false
    height: Math.max(36, Math.round(40 * uiScale))
    radius: height / 2
    implicitWidth: Math.min(parent ? parent.width - 32 : 360, toastLabel.implicitWidth + 32)
    width: implicitWidth

    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

    function showToast(text) {
        root.message = text
        root.opacity = 1
        hideTimer.restart()
    }

    Timer {
        id: hideTimer
        interval: root.durationMs
        onTriggered: root.opacity = 0
    }

    Label {
        id: toastLabel
        anchors.centerIn: parent
        text: root.message
        color: root.colorTextPrimary
        font.pixelSize: 13
        font.weight: Font.Medium
        elide: Text.ElideRight
        maximumLineCount: 1
    }
}
