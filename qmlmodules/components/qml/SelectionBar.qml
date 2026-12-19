/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Contextual floating Selection bottom pill for v1.0.0 Core UI.
 * Modes: Freehand, Rectangle, Ellipse, Automatic.
 * Actions: Invert, Feather, Copy, Cut, Paste, Clear, Done.
 */
Rectangle {
    id: root

    property var selectionFacade: null
    property real uiScale: 1.0
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    readonly property bool isActive: selectionFacade ? selectionFacade.active : false
    visible: opacity > 0.01
    opacity: isActive ? 1.0 : 0.0
    enabled: isActive
    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
    height: Math.max(52, Math.round(60 * uiScale))
    radius: 18
    color: colorSurfacePopover
    border.width: 1
    border.color: colorHairline
    implicitWidth: Math.min(parent ? parent.width - 24 : 760, rowLayout.implicitWidth + 16)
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
                    { id: "freehand",  label: qsTr("Free") },
                    { id: "rectangle", label: qsTr("Rect") },
                    { id: "ellipse",   label: qsTr("Ellipse") },
                    { id: "automatic", label: qsTr("Auto") },
                     { id: "contiguous", label: qsTr("Contig") }
                ]
                delegate: Button {
                    readonly property bool isActive: root.selectionFacade && root.selectionFacade.activeMode === modelData.id
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, lbl.implicitWidth + 16)
                    onClicked: if (root.selectionFacade) root.selectionFacade.selectMode(modelData.id)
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
                    readonly property bool isDone: modelData.id === "done"
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, actLbl.implicitWidth + 16)
                    onClicked: if (root.selectionFacade) root.selectionFacade.triggerAction(modelData.id)
                    background: Rectangle {
                        radius: 12
                        color: parent.isDone ? root.colorAccent : (parent.pressed ? AnimaTokens.controlFillStrong : "transparent")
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
