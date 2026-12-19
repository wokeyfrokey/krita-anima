/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import AnimaPreview
import "../../qmlmodules/components/qml" as AnimaUI

/**
 * Zero-compile desktop preview launcher for krita-anima Qt 6 QML views.
 * Run with:
 *   qml -style Basic -I krita-anima-figma/preview krita-anima-figma/preview/MockLauncher.qml
 */
ApplicationWindow {
    id: win
    visible: true
    width: 1280
    height: 920
    title: qsTr("Krita Anima — v2.1.0-desktop-parity")
    color: "#0C0C10"

    property int simWidth: 1180
    property int simHeight: 820
    property string simPresetName: "Tablet (1180×820)"
    property string screenMode: "canvas" // "gallery" | "canvas"
    property string canvasBgMode: "checker" // "checker" | "paper" | "grid"

    Component.onCompleted: {
        MockData.toastHandler = function(msg) {
            if (canvasShellLoader.item) {
                canvasShellLoader.item.showToast(msg)
            }
        }
        MockData.topBarFacade.onGalleryRequested = function() {
            win.screenMode = "gallery"
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Top debug strip (separate from simulated app viewport)
        Rectangle {
            Layout.fillWidth: true
            height: 52
            color: "#1C1C1E"
            border.width: 1
            border.color: "#22FFFFFF"

            Flickable {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                contentWidth: debugRow.implicitWidth
                contentHeight: height
                clip: true

                RowLayout {
                    id: debugRow
                    height: parent.height
                    spacing: 8

                    Label {
                        text: qsTr("Viewport:")
                        color: "#98989D"
                        font.pixelSize: 12
                    }

                    Button {
                        text: qsTr("Phone (390×844)")
                        onClicked: { win.simWidth = 390; win.simHeight = 844; win.simPresetName = "Phone (390×844)" }
                    }
                    Button {
                        text: qsTr("Narrow (600×800)")
                        onClicked: { win.simWidth = 600; win.simHeight = 800; win.simPresetName = "Narrow Tablet (600×800)" }
                    }
                    Button {
                        text: qsTr("Tablet (1180×820)")
                        onClicked: { win.simWidth = 1180; win.simHeight = 820; win.simPresetName = "Tablet (1180×820)" }
                    }
                    Button {
                        text: qsTr("Desktop (1536×864)")
                        onClicked: { win.simWidth = 1536; win.simHeight = 864; win.simPresetName = "Desktop (1536×864)" }
                    }

                    Rectangle { width: 1; height: 24; color: "#33FFFFFF" }

                    Label {
                        text: qsTr("Scale:")
                        color: "#98989D"
                        font.pixelSize: 12
                    }
                    Repeater {
                        model: [
                            { val: 0.75, label: "75%" },
                            { val: 1.00, label: "100%" },
                            { val: 1.25, label: "125%" },
                            { val: 1.50, label: "150%" }
                        ]
                        delegate: Button {
                            text: modelData.label
                            highlighted: Math.abs(MockData.actionsFacade.uiScale - modelData.val) < 0.025
                            onClicked: MockData.actionsFacade.setUiScale(modelData.val)
                        }
                    }

                    Rectangle { width: 1; height: 24; color: "#33FFFFFF" }

                    Label {
                        text: qsTr("BG:")
                        color: "#98989D"
                        font.pixelSize: 12
                    }
                    Button {
                        text: qsTr("Checker")
                        highlighted: win.canvasBgMode === "checker"
                        onClicked: win.canvasBgMode = "checker"
                    }
                    Button {
                        text: qsTr("Paper")
                        highlighted: win.canvasBgMode === "paper"
                        onClicked: win.canvasBgMode = "paper"
                    }
                    Button {
                        text: qsTr("Grid")
                        highlighted: win.canvasBgMode === "grid"
                        onClicked: win.canvasBgMode = "grid"
                    }

                    Rectangle { width: 1; height: 24; color: "#33FFFFFF" }

                    Button {
                        text: qsTr("Gallery")
                        highlighted: win.screenMode === "gallery"
                        onClicked: win.screenMode = "gallery"
                    }
                    Button {
                        text: qsTr("Canvas Shell")
                        highlighted: win.screenMode === "canvas"
                        onClicked: win.screenMode = "canvas"
                    }
                    Button {
                        text: qsTr("Setup Wizard")
                        highlighted: !MockData.setupWizardFacade.completed
                        onClicked: {
                            win.screenMode = "canvas"
                            MockData.setupWizardFacade.resetWizard()
                        }
                    }

                    Rectangle { width: 1; height: 24; color: "#33FFFFFF" }

                    Button {
                        text: qsTr("Selection Bar")
                        onClicked: MockData.selectionFacade.active = !MockData.selectionFacade.active
                    }
                    Button {
                        text: qsTr("Transform Bar")
                        onClicked: MockData.transformFacade.active = !MockData.transformFacade.active
                    }
                    Button {
                        text: qsTr("Adjustments")
                        onClicked: MockData.adjustmentsFacade.popoverOpen = !MockData.adjustmentsFacade.popoverOpen
                    }
                    Button {
                        text: qsTr("Color-Drop")
                        onClicked: {
                            if (canvasShellLoader.item) {
                                canvasShellLoader.item.colorDropActive = !canvasShellLoader.item.colorDropActive
                            }
                        }
                    }
                    Button {
                        text: qsTr("Toast")
                        onClicked: MockData.notify("Undid Paint Stroke")
                    }
                    Button {
                        text: qsTr("Flip Sidebar")
                        onClicked: {
                            MockData.thumbSidebarFacade.alignRight = !MockData.thumbSidebarFacade.alignRight
                            MockData.actionsFacade.sidebarOnRight = MockData.thumbSidebarFacade.alignRight
                        }
                    }
                    Button {
                        visible: win.simWidth >= 1280
                        text: qsTr("Pin Panels")
                        highlighted: MockData.actionsFacade.pinDesktopPanels
                        onClicked: MockData.actionsFacade.pinDesktopPanels = !MockData.actionsFacade.pinDesktopPanels
                    }
                    Button {
                        text: qsTr("Loupe")
                        onClicked: {
                            if (MockData.loupeFacade.active) MockData.loupeFacade.cancelSampling()
                            else MockData.loupeFacade.beginSampling(Qt.point(win.simWidth * 0.5, win.simHeight * 0.52), MockData.colorFacade.foregroundColor)
                        }
                    }
                    Button {
                        text: qsTr("Quick Menu")
                        onClicked: {
                            if (MockData.radialMenuFacade.menuOpen) MockData.radialMenuFacade.dismiss()
                            else MockData.radialMenuFacade.openAt(Qt.point(win.simWidth * 0.5, win.simHeight * 0.5))
                        }
                    }
                    Button {
                        text: qsTr("Tool Options")
                        onClicked: MockData.toolOptionsFacade.popoverOpen = !MockData.toolOptionsFacade.popoverOpen
                    }

                    Rectangle { width: 1; height: 24; color: "#33FFFFFF" }

                    Button {
                        text: qsTr("Illustration")
                        highlighted: MockData.studioModeFacade.activeMode === 0
                        onClicked: MockData.studioModeFacade.activeMode = 0
                    }
                    Button {
                        text: qsTr("Animation")
                        highlighted: MockData.studioModeFacade.activeMode === 1
                        onClicked: MockData.studioModeFacade.activeMode = 1
                    }
                    Button {
                        text: qsTr("Comic")
                        highlighted: MockData.studioModeFacade.activeMode === 2
                        onClicked: MockData.studioModeFacade.activeMode = 2
                    }
                }
            }
        }

        // Centered simulated viewport stage
        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            Rectangle {
                id: viewportFrame
                anchors.centerIn: parent
                readonly property real fitScale: Math.min(1.0, (parent.width - 32) / win.simWidth, (parent.height - 32) / win.simHeight)
                width: win.simWidth
                height: win.simHeight
                scale: fitScale
                color: "#1C1C1E"
                border.width: 2
                border.color: "#33FFFFFF"
                clip: true

                // Simulated interactive canvas background: checkerboard / paper / grid
                Grid {
                    visible: win.screenMode === "canvas"
                    anchors.centerIn: parent
                    width: Math.min(parent.width * 0.82, 920)
                    height: Math.min(parent.height * 0.78, 640)
                    columns: 16
                    rows: 12

                    Repeater {
                        model: 192
                        Rectangle {
                            width: parent.width / 16
                            height: parent.height / 12
                            readonly property int row: Math.floor(index / 16)
                            readonly property int col: index % 16
                            color: win.canvasBgMode === "paper"
                                   ? "#F7F7FA"
                                   : (win.canvasBgMode === "grid"
                                      ? "#1E222B"
                                      : (((row + col) % 2 === 0) ? "#2B2B34" : "#22222A"))
                            border.width: win.canvasBgMode === "grid" ? 1 : 0
                            border.color: win.canvasBgMode === "grid" ? "#330A84FF" : "transparent"
                        }
                    }
                }

                // Tapping empty simulated canvas dismisses unpinned popovers
                MouseArea {
                    visible: win.screenMode === "canvas"
                    anchors.fill: parent
                    onClicked: {
                        if (canvasShellLoader.item) {
                            canvasShellLoader.item.dismissAllPopovers()
                        }
                    }
                }

                // Screen Mode: Gallery
                AnimaUI.GalleryScreen {
                    visible: win.screenMode === "gallery"
                    anchors.fill: parent
                    galleryModel: MockData.galleryModel
                }

                // Screen Mode: Canvas Shell
                Loader {
                    id: canvasShellLoader
                    anchors.fill: parent
                    active: true
                    visible: win.screenMode === "canvas"
                    sourceComponent: Component {
                        AnimaUI.AnimaCanvasShell {
                            anchors.fill: parent
                            topBarFacade: MockData.topBarFacade
                            thumbSidebarFacade: MockData.thumbSidebarFacade
                            layersModel: MockData.layersModel
                            actionsFacade: MockData.actionsFacade
                            adjustmentsFacade: MockData.adjustmentsFacade
                            selectionFacade: MockData.selectionFacade
                            transformFacade: MockData.transformFacade
                            brushModel: MockData.brushModel
                            colorFacade: MockData.colorFacade
                            radialMenuFacade: MockData.radialMenuFacade
                            loupeFacade: MockData.loupeFacade
                            legacyDialogBridge: MockData.legacyDialogBridge
                            toolOptionsFacade: MockData.toolOptionsFacade
                            studioModeFacade: MockData.studioModeFacade
                            timelineFacade: MockData.timelineFacade
                            comicFacade: MockData.comicFacade
                            setupWizardFacade: MockData.setupWizardFacade
                        }
                    }
                }
            }
        }

        // Footer readout
        Rectangle {
            Layout.fillWidth: true
            height: 28
            color: "#101012"
            border.width: 1
            border.color: "#22FFFFFF"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 12
                anchors.rightMargin: 12

                Label {
                    text: win.simPresetName + " · Mode: " + (win.screenMode === "gallery" ? "Gallery" : "Canvas Shell")
                    color: "#98989D"
                    font.pixelSize: 11
                    Layout.fillWidth: true
                }

                Label {
                    text: "StudioMode: " + (MockData.studioModeFacade.activeMode === 0 ? "Illustration" : (MockData.studioModeFacade.activeMode === 1 ? "Animation" : "Comic"))
                          + " · v2ModesEnabled: " + MockData.studioModeFacade.v2ModesEnabled
                    color: "#98989D"
                    font.pixelSize: 11
                }
            }
        }
    }
}
