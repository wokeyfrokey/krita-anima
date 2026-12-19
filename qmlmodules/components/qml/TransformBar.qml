/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Contextual floating Transform bottom pill for v1.0.0 Core UI.
 * Modes: Freeform, Uniform, Distort, Warp, Cage/Mesh.
 * Actions: Flip H/V, Reset, Apply, Cancel + Non-Destructive Transform Mask toggle.
 */
Rectangle {
    id: root

    property var transformFacade: null
    property real uiScale: 1.0
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    readonly property bool isActive: transformFacade ? transformFacade.active : false
    visible: opacity > 0.01
    opacity: isActive ? 1.0 : 0.0
    enabled: isActive
    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    height: Math.max(52, Math.round(60 * uiScale))
    radius: 18
    color: colorSurfacePopover
    border.width: 1
    border.color: colorHairline
    implicitWidth: Math.min(parent ? parent.width - 24 : 840, rowLayout.implicitWidth + 16)
    width: implicitWidth

    Flickable {
        anchors.fill: parent
        anchors.leftMargin: 8
        anchors.rightMargin: 8
        contentWidth: rowLayout.implicitWidth
        contentHeight: height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        RowLayout {
            id: rowLayout
            height: parent.height
            spacing: 4

            Repeater {
                model: [
                    { id: "freeform",  label: qsTr("Freeform") },
                    { id: "uniform",   label: qsTr("Uniform") },
                    { id: "distort",   label: qsTr("Distort") },
                    { id: "warp",      label: qsTr("Warp") },
                    { id: "cage_mesh", label: qsTr("Cage/Mesh") }
                ]
                delegate: Button {
                    readonly property bool isActive: root.transformFacade && root.transformFacade.activeMode === modelData.id
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, lbl.implicitWidth + 14)
                    onClicked: if (root.transformFacade) root.transformFacade.selectMode(modelData.id)
                    background: Rectangle {
                        radius: 12
                        color: parent.isActive ? root.accentTint : "transparent"
                    }
                    contentItem: Label {
                        id: lbl
                        text: modelData.label
                        color: parent.isActive ? root.colorAccent : root.colorTextPrimary
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Rectangle { width: 1; height: 28; color: root.colorHairline }

            IosSwitch {
                text: qsTr("Mask")
                implicitHeight: root.minTouch
                checked: root.transformFacade ? root.transformFacade.nonDestructiveMask : false
                onToggled: if (root.transformFacade) root.transformFacade.nonDestructiveMask = checked
            }

            Repeater {
                model: [
                    { id: "flip_h", label: qsTr("Flip H") },
                    { id: "flip_v", label: qsTr("Flip V") },
                    { id: "reset",  label: qsTr("Reset") },
                    { id: "cancel", label: qsTr("Cancel") },
                    { id: "apply",  label: qsTr("Apply") }
                ]
                delegate: Button {
                    readonly property bool isApply: modelData.id === "apply"
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, actLbl.implicitWidth + 14)
                    onClicked: if (root.transformFacade) root.transformFacade.triggerAction(modelData.id)
                    background: Rectangle {
                        radius: 12
                        color: parent.isApply ? root.colorAccent : (parent.pressed ? AnimaTokens.controlFillStrong : "transparent")
                    }
                    contentItem: Label {
                        id: actLbl
                        text: modelData.label
                        color: root.colorTextPrimary
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }
    }
}
