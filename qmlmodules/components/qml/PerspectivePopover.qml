/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Compact perspective-guide popover (v2.0.0 Comic Mode, Batch 16).
 * Presets: 1-Pt | 2-Pt | 3-Pt | Isometric | Fisheye, plus guide-visibility
 * and snap toggles and a reset action bridged to the desktop Perspective
 * Assistant. Triggered from ComicModePill and ToolOptionsPopover; converts
 * to a bottom sheet when width < 600dp.
 */
PopoverCard {
    id: root

    property var perspectiveFacade: null
    property real uiScale: 1.0
    readonly property bool isCompact: parent ? parent.width < 600 : false
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color colorHairline: AnimaTokens.borderHairline
    //! Accent-derived active/press tints (computed, never literal hex).
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)
    readonly property var presetDefs: [
        { id: "1pt", label: qsTr("1-Pt") },
        { id: "2pt", label: qsTr("2-Pt") },
        { id: "3pt", label: qsTr("3-Pt") },
        { id: "isometric", label: qsTr("Iso") },
        { id: "fisheye", label: qsTr("Fisheye") }
    ]

    visible: perspectiveFacade ? perspectiveFacade.popoverOpen : false
    modal: false
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    width: isCompact ? (parent ? parent.width : 360) : 320
    height: contentColumn.implicitHeight + topPadding + bottomPadding
    x: isCompact ? 0 : Math.max(8, (parent ? parent.width : 800) / 2 - width / 2)
    y: isCompact ? (parent ? parent.height - height : 0)
                 : Math.max(AnimaTokens.spaceLg + AnimaTokens.topBarHeight + AnimaTokens.spaceMd,
                            (parent ? parent.height : 800) / 2 - height / 2)
    padding: AnimaTokens.spaceLg

    onClosed: {
        if (root.perspectiveFacade && root.perspectiveFacade.popoverOpen) {
            root.perspectiveFacade.dismiss()
        }
    }

    ColumnLayout {
        id: contentColumn
        anchors.fill: parent
        spacing: AnimaTokens.spaceMd

        Label {
            text: qsTr("Perspective Guides")
            color: root.colorTextPrimary
            font.pixelSize: 15
            font.weight: Font.DemiBold
        }

        // Preset grid (each pill >= 44dp)
        GridLayout {
            Layout.fillWidth: true
            columns: 3
            columnSpacing: 6
            rowSpacing: 6

            Repeater {
                model: root.presetDefs
                delegate: Button {
                    required property var modelData
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.minTouch
                    Accessible.name: qsTr("Perspective preset %1").arg(modelData.label)
                    onClicked: if (root.perspectiveFacade) root.perspectiveFacade.setPreset(modelData.id)
                    background: Rectangle {
                        radius: 12
                        color: root.perspectiveFacade && root.perspectiveFacade.preset === modelData.id
                               ? root.accentTint : AnimaTokens.borderHairline
                        border.width: root.perspectiveFacade && root.perspectiveFacade.preset === modelData.id
                                      ? 1 : 0
                        border.color: root.colorAccent
                    }
                    contentItem: Label {
                        text: modelData.label
                        color: root.perspectiveFacade && root.perspectiveFacade.preset === modelData.id
                               ? root.colorAccent : root.colorTextPrimary
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: root.colorHairline }

        IosSwitch {
            Layout.fillWidth: true
            implicitHeight: root.minTouch
            text: qsTr("Show guides")
            checked: root.perspectiveFacade ? root.perspectiveFacade.guidesVisible : false
            onToggled: if (root.perspectiveFacade) root.perspectiveFacade.guidesVisible = checked
        }

        IosSwitch {
            Layout.fillWidth: true
            implicitHeight: root.minTouch
            text: qsTr("Snap to grid")
            checked: root.perspectiveFacade ? root.perspectiveFacade.snapEnabled : false
            onToggled: if (root.perspectiveFacade) root.perspectiveFacade.snapEnabled = checked
        }

        PillButton {
            Layout.fillWidth: true
            flat: true
            Layout.preferredHeight: root.minTouch
            text: qsTr("Reset guides")
            Accessible.name: qsTr("Reset perspective guides")
            onClicked: if (root.perspectiveFacade) root.perspectiveFacade.resetGuides()
        }
    }
}
