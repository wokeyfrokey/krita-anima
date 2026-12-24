/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Floating contextual bottom pill for v2.0.0 Comic Mode.
 * V2.0.0 bottom chrome aligned with the contextual-bar family: 45dp glass
 * popover surface (radius 16, popover shadow), 27dp PillTabs with >= 44dp hit
 * targets, hairline divider, Assistants toggle and action pills.
 * Tools: Panel Cut / Gutter, Vector Node Edit, Text / Word Balloon,
 * Screentone / Halftone, Colorize Mask (Update / Convert), and
 * Perspective / Panel Assistants toggle.
 */
Item {
    id: root

    property var comicFacade: null
    property var perspectiveFacade: null
    property real uiScale: 1.0
    //! Upper bound supplied by the hosting slot (shell width minus margins).
    //! Kept independent from parent.width so the content-sized pill inside a
    //! width-follows-item loader has no circular width binding.
    property real maxWidth: 820
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property int visualTab: 27
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue

    height: Math.max(45, Math.round(45 * uiScale))
    implicitWidth: comicRow.implicitWidth + 26
    width: Math.min(implicitWidth, maxWidth)

    Behavior on opacity { NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic } }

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
        contentWidth: comicRow.implicitWidth
        contentHeight: height
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        RowLayout {
            id: comicRow
            y: Math.round((flick.height - height) / 2)
            height: root.minTouch
            spacing: 8

            Repeater {
                model: [
                    { id: "panel_cut",    label: qsTr("Panel Cut") },
                    { id: "vector_node",  label: qsTr("Node Edit") },
                    { id: "text_balloon", label: qsTr("Balloon") },
                    { id: "screentone",   label: qsTr("Halftone") }
                ]
                delegate: Button {
                    id: toolBtn
                    readonly property bool isActive: root.comicFacade && root.comicFacade.activeComicTool === modelData.id
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, lbl.implicitWidth + 24)
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: modelData.label
                    Accessible.name: modelData.label
                    onClicked: if (root.comicFacade) root.comicFacade.selectTool(modelData.id)
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualTab
                            radius: AnimaTokens.radiusPill
                            color: toolBtn.isActive ? root.colorAccent
                                 : toolBtn.pressed ? AnimaTokens.controlFillStrong
                                 : AnimaTokens.controlFill
                            border.width: toolBtn.isActive ? 0 : 1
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
                            color: toolBtn.isActive ? root.colorTextPrimary : root.colorTextSecondary
                            font.pixelSize: 13
                            font.weight: toolBtn.isActive ? Font.DemiBold : Font.Medium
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

            IosSwitch {
                text: qsTr("Assistants")
                implicitHeight: root.minTouch
                font.pixelSize: 13
                checked: root.comicFacade ? root.comicFacade.assistantsEnabled : false
                onToggled: if (root.comicFacade) root.comicFacade.assistantsEnabled = checked
            }

            Button {
                id: perspBtn
                implicitHeight: root.minTouch
                implicitWidth: Math.max(root.minTouch, perspLbl.implicitWidth + 24)
                onClicked: if (root.perspectiveFacade) root.perspectiveFacade.popoverOpen = true
                Accessible.name: qsTr("Perspective guides")
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width
                        height: root.visualTab
                        radius: AnimaTokens.radiusPill
                        color: perspBtn.pressed ? AnimaTokens.controlFillStrong : AnimaTokens.controlFill
                        border.width: 1
                        border.color: root.colorHairline
                    }
                }
                contentItem: Item {
                    implicitWidth: perspLbl.implicitWidth
                    implicitHeight: perspLbl.implicitHeight
                    Text {
                        id: perspLbl
                        anchors.centerIn: parent
                        text: qsTr("Perspective")
                        color: root.colorTextSecondary
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }
                }
            }

            Button {
                id: updBtn
                implicitHeight: root.minTouch
                implicitWidth: Math.max(root.minTouch, updLbl.implicitWidth + 24)
                onClicked: if (root.comicFacade) root.comicFacade.updateColorizeMask()
                Accessible.name: qsTr("Update colorize mask")
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width
                        height: root.visualTab
                        radius: AnimaTokens.radiusPill
                        color: updBtn.pressed ? AnimaTokens.controlFillStrong : AnimaTokens.controlFill
                        border.width: 1
                        border.color: root.colorHairline
                    }
                }
                contentItem: Item {
                    implicitWidth: updLbl.implicitWidth
                    implicitHeight: updLbl.implicitHeight
                    Text {
                        id: updLbl
                        anchors.centerIn: parent
                        text: qsTr("Update Mask")
                        color: root.colorTextSecondary
                        font.pixelSize: 13
                        font.weight: Font.Medium
                    }
                }
            }

            Button {
                id: convBtn
                implicitHeight: root.minTouch
                implicitWidth: Math.max(root.minTouch, convLbl.implicitWidth + 24)
                onClicked: if (root.comicFacade) root.comicFacade.convertColorizeMaskToPaint()
                Accessible.name: qsTr("Convert colorize mask to paint layer")
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width
                        height: root.visualTab
                        radius: AnimaTokens.radiusPill
                        color: convBtn.pressed ? Qt.darker(root.colorAccent, 1.1) : root.colorAccent
                    }
                }
                contentItem: Item {
                    implicitWidth: convLbl.implicitWidth
                    implicitHeight: convLbl.implicitHeight
                    Text {
                        id: convLbl
                        anchors.centerIn: parent
                        text: qsTr("Convert")
                        color: root.colorTextPrimary
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }
                }
            }
        }
    }
}
