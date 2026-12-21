/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Contextual floating Transform bottom bar for v1.0.0 Core UI.
 * Figma 05_Overlays_Menus / SelectionTransformBar (4:204): shared 45dp glass
 * popover bar (radius 16, popover shadow), 27dp PillTabs with >= 44dp hit
 * targets, hairline divider, Non-Destructive "Mask" toggle, action pills.
 * Modes: Freeform, Uniform, Distort, Warp, Cage/Mesh.
 * Actions: Flip H/V, Reset, Apply, Cancel + Non-Destructive Transform Mask toggle.
 */
Item {
    id: root

    property var transformFacade: null
    property real uiScale: 1.0
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property int visualTab: 27
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue

    readonly property bool isActive: transformFacade ? transformFacade.active : false

    visible: opacity > 0.01
    opacity: isActive ? 1.0 : 0.0
    enabled: isActive
    Behavior on opacity { NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic } }
    height: Math.max(45, Math.round(45 * uiScale))
    implicitWidth: Math.min(parent ? parent.width - 24 : 840, rowLayout.implicitWidth + 26)
    width: implicitWidth

    GlassSurface {
        anchors.fill: parent
        cornerRadius: AnimaTokens.radiusPopover
        surfaceColor: AnimaTokens.popoverBg
        shadowColor: AnimaTokens.popoverShadow
        shadowRadius: AnimaTokens.popoverShadowRadius
        shadowOffsetY: AnimaTokens.popoverShadowOffsetY
    }

    Flickable {
        id: flick
        anchors.fill: parent
        anchors.leftMargin: 13
        anchors.rightMargin: 13
        contentWidth: rowLayout.implicitWidth
        contentHeight: height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        RowLayout {
            id: rowLayout
            y: Math.round((flick.height - height) / 2)
            height: root.minTouch
            spacing: 8

            Repeater {
                model: [
                    { id: "freeform",  label: qsTr("Freeform") },
                    { id: "uniform",   label: qsTr("Uniform") },
                    { id: "distort",   label: qsTr("Distort") },
                    { id: "warp",      label: qsTr("Warp") },
                    { id: "cage_mesh", label: qsTr("Cage/Mesh") }
                ]
                delegate: Button {
                    id: modeBtn
                    readonly property bool isActive: root.transformFacade && root.transformFacade.activeMode === modelData.id
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, lbl.implicitWidth + 24)
                    Accessible.name: qsTr("%1 transform mode").arg(modelData.label)
                    onClicked: if (root.transformFacade) root.transformFacade.selectMode(modelData.id)
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualTab
                            radius: AnimaTokens.radiusPill
                            color: modeBtn.isActive ? root.colorAccent
                                 : modeBtn.pressed ? AnimaTokens.controlFillStrong
                                 : AnimaTokens.controlFill
                            border.width: modeBtn.isActive ? 0 : 1
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        implicitWidth: lbl.implicitWidth
                        implicitHeight: lbl.implicitHeight
                        Text {
                            id: lbl
                            anchors.centerIn: parent
                            text: modelData.label
                            color: modeBtn.isActive ? root.colorTextPrimary : root.colorTextSecondary
                            font.pixelSize: 13
                            font.weight: modeBtn.isActive ? Font.DemiBold : Font.Medium
                        }
                    }
                }
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 27
                Layout.alignment: Qt.AlignVCenter
                color: root.colorHairline
            }

            // Figma "Non-Destructive Toggle": 87x24 Mask label + 42x24 switch.
            IosSwitch {
                text: qsTr("Mask")
                implicitHeight: root.minTouch
                implicitWidth: 87
                leftPadding: 0
                rightPadding: 0
                spacing: 8
                font.pixelSize: 13
                checked: root.transformFacade ? root.transformFacade.nonDestructiveMask : false
                onToggled: if (root.transformFacade) root.transformFacade.nonDestructiveMask = checked
            }

            Rectangle {
                Layout.preferredWidth: 1
                Layout.preferredHeight: 27
                Layout.alignment: Qt.AlignVCenter
                color: root.colorHairline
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
                    id: actBtn
                    readonly property bool isApply: modelData.id === "apply"
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, actLbl.implicitWidth + 24)
                    Accessible.name: qsTr("Transform: %1").arg(modelData.label)
                    onClicked: if (root.transformFacade) root.transformFacade.triggerAction(modelData.id)
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualTab
                            radius: AnimaTokens.radiusPill
                            color: actBtn.isApply ? root.colorAccent
                                 : actBtn.pressed ? AnimaTokens.controlFillStrong
                                 : AnimaTokens.controlFill
                            border.width: actBtn.isApply ? 0 : 1
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        implicitWidth: actLbl.implicitWidth
                        implicitHeight: actLbl.implicitHeight
                        Text {
                            id: actLbl
                            anchors.centerIn: parent
                            text: modelData.label
                            color: actBtn.isApply ? root.colorTextPrimary : root.colorTextSecondary
                            font.pixelSize: 13
                            font.weight: actBtn.isApply ? Font.DemiBold : Font.Medium
                        }
                    }
                }
            }
        }
    }
}
