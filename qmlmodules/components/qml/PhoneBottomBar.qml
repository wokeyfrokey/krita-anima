/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Compact Phone (< 600dp) bottom thumb toolbar for v1.0.0 Core UI.
 * Holds primary drawing tools: Brush, Smudge, Eraser, Layers, Active Color dot.
 * All touch targets >= 48dp.
 */
Rectangle {
    id: root

    property var topBarFacade: null
    property var studioModeFacade: null
    property var timelineFacade: null
    property var comicFacade: null
    property real uiScale: 1.0
    readonly property int activeMode: studioModeFacade ? studioModeFacade.activeMode : 0
    readonly property int minTouch: Math.max(44, Math.round(48 * uiScale))
    readonly property color colorSurfaceChrome: AnimaTokens.glassBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorAccent: AnimaTokens.accentBlue

    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    height: Math.max(56, Math.round(64 * uiScale))
    radius: 20
    color: colorSurfaceChrome
    border.width: 1
    border.color: colorHairline

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 6

        Repeater {
            model: root.activeMode === 1
                   ? [
                       { id: "brush",   text: qsTr("B"),  name: qsTr("Brush"),        isAction: false },
                       { id: "eraser",  text: qsTr("E"),  name: qsTr("Eraser"),       isAction: false },
                       { id: "add_key", text: qsTr("+K"), name: qsTr("Add Keyframe"), isAction: true }
                     ]
                   : (root.activeMode === 2
                      ? [
                          { id: "brush",   text: qsTr("I"), name: qsTr("Ink Brush"),       isAction: false },
                          { id: "fill",    text: qsTr("F"), name: qsTr("Update Colorize"), isAction: true },
                          { id: "balloon", text: qsTr("T"), name: qsTr("Text / Balloon"),  isAction: false }
                        ]
                      : [
                          { id: "brush",  text: qsTr("B"), name: qsTr("Brush"),  isAction: false },
                          { id: "smudge", text: qsTr("S"), name: qsTr("Smudge"), isAction: false },
                          { id: "eraser", text: qsTr("E"), name: qsTr("Eraser"), isAction: false }
                        ])
            delegate: Button {
                readonly property bool active: modelData.isAction
                    ? false
                    : (modelData.id === "balloon"
                       ? Boolean(root.comicFacade && root.comicFacade.activeComicTool === "text_balloon")
                       : Boolean(root.topBarFacade && root.topBarFacade.activeTool === modelData.id))
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                Accessible.name: modelData.name
                onClicked: {
                    if (modelData.id === "add_key" && root.timelineFacade) {
                        root.timelineFacade.addBlankFrame()
                    } else if (modelData.id === "fill" && root.comicFacade) {
                        root.comicFacade.updateColorizeMask()
                    } else if (modelData.id === "balloon" && root.comicFacade) {
                        root.comicFacade.selectTool("text_balloon")
                    } else if (root.topBarFacade) {
                        root.topBarFacade.activateTool(modelData.id)
                    }
                }
                background: Rectangle {
                    radius: 14
                    color: parent.active
                           ? "#380A84FF"
                           : (modelData.isAction ? AnimaTokens.borderHairline : (parent.pressed ? AnimaTokens.borderHairline : "transparent"))
                    border.width: modelData.isAction ? 1 : 0
                    border.color: root.colorHairline
                }
                contentItem: Label {
                    text: modelData.text
                    color: parent.active ? root.colorAccent : root.colorTextPrimary
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        Button {
            Layout.fillWidth: true
            implicitHeight: root.minTouch
            Accessible.name: qsTr("Layers")
            onClicked: if (root.topBarFacade) root.topBarFacade.toggleLayers()
            background: Rectangle {
                radius: 14
                color: parent.pressed ? "#330A84FF" : "transparent"
            }
            contentItem: Label {
                text: qsTr("L")
                color: root.colorTextPrimary
                font.pixelSize: 16
                font.weight: Font.DemiBold
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        Button {
            Layout.fillWidth: true
            implicitHeight: root.minTouch
            Accessible.name: qsTr("Active Color")
            onClicked: if (root.topBarFacade) root.topBarFacade.toggleColor()
            background: Rectangle { color: "transparent" }
            contentItem: Item {
                Rectangle {
                    anchors.centerIn: parent
                    width: 30
                    height: 30
                    radius: 15
                    color: root.topBarFacade ? root.topBarFacade.activeColor : root.colorAccent
                    border.width: 2
                    border.color: AnimaTokens.textPrimary
                }
            }
        }
    }
}
