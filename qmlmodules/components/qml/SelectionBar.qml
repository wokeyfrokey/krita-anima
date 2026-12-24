/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Contextual floating Selection bottom bar for v1.0.0 Core UI.
 * Figma 05_Overlays_Menus / SelectionTransformBar (4:204): 45dp glass popover
 * bar (radius 16, popover shadow), 33dp tabs (radius 10) concentric inside
 * the 6dp vertical inset, 8dp horizontal inner padding (spaceSm), 6dp
 * sibling pill gap, >= 44dp hit targets, hairline divider with 8dp symmetric
 * clearance.
 * Modes: Freehand, Rectangle, Ellipse, Automatic, Contiguous.
 * Actions: Invert, Feather, Copy, Cut, Paste, Clear, Done.
 */
Item {
    id: root

    property var selectionFacade: null
    property real uiScale: 1.0
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property int visualTab: 33
    // 6dp vertical inner padding (16 - 6 = 10 concentric tile radius) + 8dp
    // horizontal padding; dividers get 8dp (spaceSm) of clearance both sides.
    readonly property int barPaddingV: 6
    readonly property int barPaddingH: AnimaTokens.spaceSm
    readonly property int pillSpacing: 6
    readonly property int dividerMargin: Math.max(0, AnimaTokens.spaceSm - root.pillSpacing)
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue

    readonly property bool isActive: selectionFacade ? selectionFacade.active : false

    visible: opacity > 0.01
    opacity: isActive ? 1.0 : 0.0
    enabled: isActive
    Behavior on opacity { NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic } }
    height: Math.max(45, Math.round(45 * uiScale))
    implicitWidth: Math.min(parent ? parent.width - AnimaTokens.spaceLg * 2 : 760,
                            rowLayout.implicitWidth + root.barPaddingH * 2)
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
        anchors.leftMargin: root.barPaddingH
        anchors.rightMargin: root.barPaddingH
        contentWidth: rowLayout.implicitWidth
        contentHeight: height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        RowLayout {
            id: rowLayout
            y: Math.round((flick.height - height) / 2)
            height: root.minTouch
            spacing: root.pillSpacing

            Repeater {
                model: [
                    { id: "freehand",  label: qsTr("Free") },
                    { id: "rectangle", label: qsTr("Rect") },
                    { id: "ellipse",   label: qsTr("Ellipse") },
                    { id: "automatic", label: qsTr("Auto") },
                    { id: "contiguous", label: qsTr("Contig") }
                ]
                delegate: Button {
                    id: modeBtn
                    readonly property bool isActive: root.selectionFacade && root.selectionFacade.activeMode === modelData.id
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, lbl.implicitWidth + 24)
                    Accessible.name: qsTr("%1 selection mode").arg(modelData.label)
                    onClicked: if (root.selectionFacade) root.selectionFacade.selectMode(modelData.id)
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualTab
                            radius: AnimaTokens.radiusButton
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
                Layout.leftMargin: root.dividerMargin
                Layout.rightMargin: root.dividerMargin
                color: root.colorHairline
            }

            Repeater {
                model: [
                    { id: "invert",  label: qsTr("Invert") },
                    { id: "feather", label: qsTr("Feather") },
                    { id: "copy",    label: qsTr("Copy") },
                    { id: "cut",     label: qsTr("Cut") },
                    { id: "paste",   label: qsTr("Paste") },
                    { id: "clear",   label: qsTr("Clear") },
                    { id: "done",    label: qsTr("Done") }
                ]
                delegate: Button {
                    id: actBtn
                    readonly property bool isDone: modelData.id === "done"
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, actLbl.implicitWidth + 24)
                    Accessible.name: qsTr("Selection: %1").arg(modelData.label)
                    onClicked: if (root.selectionFacade) root.selectionFacade.triggerAction(modelData.id)
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualTab
                            radius: AnimaTokens.radiusButton
                            color: actBtn.isDone ? root.colorAccent
                                 : actBtn.pressed ? AnimaTokens.controlFillStrong
                                 : AnimaTokens.controlFill
                            border.width: actBtn.isDone ? 0 : 1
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
                            color: actBtn.isDone ? root.colorTextPrimary : root.colorTextSecondary
                            font.pixelSize: 13
                            font.weight: actBtn.isDone ? Font.DemiBold : Font.Medium
                        }
                    }
                }
            }
        }
    }
}
