/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * LTR | RTL reading-order toggle pill (Batch 17; mirrors Figma
 * 01_Components/ReadingOrderToggle, node 20:18, 99x46). Null-safe binding to
 * any drawer model exposing readingOrder + toggleReadingOrder()
 * (KisComicPagesModel, KisComicDialogueModel). ComicPagesDrawer uses the
 * full two-segment variant; ComicDialogueDrawer's sort indicator passes
 * compact: true to render the single direction arrow only.
 */
Button {
    id: root
    property var model: null
    property bool compact: false
    property real uiScale: 1.0
    readonly property bool rtl: Boolean(model && model.readingOrder === "rtl")
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    //! Accent-derived active tint (computed, never literal hex).
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    implicitHeight: Math.max(44, Math.round(44 * uiScale))
    implicitWidth: compact ? implicitHeight : Math.max(implicitHeight, Math.round(110 * uiScale))
    Accessible.name: qsTr("Toggle reading order")
    onClicked: if (model) model.toggleReadingOrder()

    background: Rectangle {
        radius: 14
        color: (root.rtl || !root.compact) ? AnimaTokens.controlFill : "transparent"
        border.width: 1
        border.color: root.compact ? "transparent" : root.colorHairline
    }
    contentItem: RowLayout {
        spacing: 4

        Label {
            visible: !root.compact
            text: qsTr("LTR")
            color: !root.rtl ? root.colorAccent : root.colorTextSecondary
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
        Label {
            visible: !root.compact
            text: qsTr("|")
            color: root.colorTextSecondary
            font.pixelSize: 11
        }
        Label {
            visible: !root.compact
            text: qsTr("RTL")
            color: root.rtl ? root.colorAccent : root.colorTextSecondary
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
        Label {
            visible: root.compact
            text: root.rtl ? qsTr("◂") : qsTr("▸")
            color: root.rtl ? root.colorAccent : root.colorTextSecondary
            font.pixelSize: 14
        }
    }
}
