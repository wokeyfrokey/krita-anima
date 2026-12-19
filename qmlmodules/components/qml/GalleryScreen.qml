/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Responsive dark-mode QML Gallery / Welcome Screen for Phase 2 MVP.
 * Replaces KisWelcomePageWidget behind a toggle inside KisQQuickWidget.
 * Tokens mirror krita-anima-figma/tokens/kis-theme-tokens.json.
 */
Item {
    id: root

    property var galleryModel: null
    property var cloudSyncProvider: null
    readonly property bool isCompact: width < 600
    readonly property int minTouch: 48
    readonly property int gridColumns: isCompact ? 2 : Math.max(3, Math.floor(width / 260))

    readonly property color colorBg: AnimaTokens.surfaceCanvas
    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    // New Canvas format selection (Batch 18 parity), fed into
    // galleryModel.createCanvasFromPreset. Facade constants are the source of
    // truth; the literals below only cover a detached preview with no model.
    property string newCanvasColorSpace: "sRGB"
    property string newCanvasBitDepth: "8-bit"
    readonly property var colorSpaceOptions: root.galleryModel
            ? root.galleryModel.colorSpaceOptions
            : ["sRGB", "Display P3", "Adobe RGB", "CMYK", "Grayscale"]
    readonly property var bitDepthOptions: root.galleryModel
            ? root.galleryModel.bitDepthOptions
            : ["8-bit", "16-bit", "32-bit float"]

    Rectangle {
        anchors.fill: parent
        color: root.colorBg
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: root.isCompact ? 12 : 24
        spacing: root.isCompact ? 12 : 16

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Label {
                text: qsTr("Gallery")
                color: root.colorTextPrimary
                font.pixelSize: 20
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }

            Button {
                id: newCanvasButton
                text: qsTr("+")
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                Accessible.name: qsTr("New Canvas")
                onClicked: presetPopup.open()

                background: Rectangle {
                    radius: 999
                    color: newCanvasButton.pressed ? Qt.darker(root.colorAccent, 1.15) : root.colorAccent
                }
                contentItem: Label {
                    text: newCanvasButton.text
                    color: root.colorTextPrimary
                    font.pixelSize: 22
                    font.weight: Font.Medium
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        GridView {
            id: artworkGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: root.galleryModel
            cellWidth: Math.floor(width / root.gridColumns)
            cellHeight: Math.floor(cellWidth * 0.78) + 48

            delegate: Item {
                width: artworkGrid.cellWidth
                height: artworkGrid.cellHeight

                Rectangle {
                    id: card
                    anchors.fill: parent
                    anchors.margins: 8
                    radius: 12
                    color: root.colorSurfaceCard
                    border.width: 1
                    border.color: root.colorHairline

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (root.galleryModel) {
                                root.galleryModel.openDocument(model.filePath)
                            }
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 6

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            radius: 8
                            color: AnimaTokens.glassBg
                            clip: true

                            Image {
                                anchors.fill: parent
                                source: model.thumbnailUrl
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                                cache: true
                            }

                            // Optional v2.0.0 cloud sync status badge (hidden by default)
                            Rectangle {
                                visible: root.cloudSyncProvider !== null && root.cloudSyncProvider !== undefined
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 6
                                width: 12
                                height: 12
                                radius: 6
                                color: AnimaTokens.semanticSuccess
                                border.width: 1
                                border.color: AnimaTokens.scrimShadow
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            text: model.title
                            color: root.colorTextPrimary
                            font.pixelSize: 13
                            elide: Text.ElideRight
                        }

                        Label {
                            Layout.fillWidth: true
                            text: model.resolutionLabel
                            color: root.colorTextSecondary
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            Label {
                anchors.centerIn: parent
                visible: artworkGrid.count === 0
                text: qsTr("Tap + to create a new canvas")
                color: root.colorTextSecondary
                font.pixelSize: 14
            }
        }
    }

    Popup {
        id: presetPopup
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        width: root.isCompact ? root.width : Math.min(420, root.width - 48)
        height: Math.min(600, root.height - 48)
        x: root.isCompact ? 0 : (root.width - width) / 2
        y: root.isCompact ? root.height - height : (root.height - height) / 2
        padding: 16

        enter: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic }
                NumberAnimation { property: "scale"; from: 0.94; to: 1.0; duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic }
            }
        }
        exit: Transition {
            ParallelAnimation {
                NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.OutCubic }
                NumberAnimation { property: "scale"; from: 1.0; to: 0.94; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.OutCubic }
            }
        }

        background: Rectangle {
            radius: root.isCompact ? 18 : 16
            color: root.colorSurfacePopover
            border.width: 1
            border.color: root.colorHairline
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 8

            Label {
                text: qsTr("New Canvas")
                color: root.colorTextPrimary
                font.pixelSize: 16
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }

            Label {
                text: qsTr("Color Space")
                color: root.colorTextSecondary
                font.pixelSize: 11
                font.weight: Font.DemiBold
            }

            Flow {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: root.colorSpaceOptions

                    delegate: Button {
                        id: spaceChip
                        required property var modelData
                        readonly property bool selected: root.newCanvasColorSpace === modelData
                        implicitHeight: root.minTouch
                        implicitWidth: Math.max(root.minTouch, spaceLabel.implicitWidth + 24)
                        Accessible.name: qsTr("Color space %1").arg(modelData)
                        onClicked: root.newCanvasColorSpace = modelData
                        background: Rectangle {
                            radius: 10
                            color: spaceChip.selected ? root.accentTint : root.colorSurfaceCard
                            border.width: 1
                            border.color: spaceChip.selected ? root.colorAccent : root.colorHairline
                        }
                        contentItem: Label {
                            id: spaceLabel
                            text: spaceChip.modelData
                            color: spaceChip.selected ? root.colorAccent : root.colorTextPrimary
                            font.pixelSize: 12
                            font.weight: spaceChip.selected ? Font.DemiBold : Font.Normal
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            Label {
                text: qsTr("Bit Depth")
                color: root.colorTextSecondary
                font.pixelSize: 11
                font.weight: Font.DemiBold
                Layout.topMargin: 4
            }

            Flow {
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: root.bitDepthOptions

                    delegate: Button {
                        id: depthChip
                        required property var modelData
                        readonly property bool selected: root.newCanvasBitDepth === modelData
                        implicitHeight: root.minTouch
                        implicitWidth: Math.max(root.minTouch, depthLabel.implicitWidth + 24)
                        Accessible.name: qsTr("Bit depth %1").arg(modelData)
                        onClicked: root.newCanvasBitDepth = modelData
                        background: Rectangle {
                            radius: 10
                            color: depthChip.selected ? root.accentTint : root.colorSurfaceCard
                            border.width: 1
                            border.color: depthChip.selected ? root.colorAccent : root.colorHairline
                        }
                        contentItem: Label {
                            id: depthLabel
                            text: depthChip.modelData
                            color: depthChip.selected ? root.colorAccent : root.colorTextPrimary
                            font.pixelSize: 12
                            font.weight: depthChip.selected ? Font.DemiBold : Font.Normal
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 6
                model: root.galleryModel ? root.galleryModel.canvasPresets : []

                delegate: Button {
                    width: ListView.view.width
                    height: root.minTouch
                    onClicked: {
                        if (root.galleryModel) {
                            root.galleryModel.createCanvasFromPreset(
                                modelData.id,
                                modelData.width,
                                modelData.height,
                                modelData.dpi,
                                root.newCanvasColorSpace,
                                root.newCanvasBitDepth
                            )
                        }
                        presetPopup.close()
                    }

                    background: Rectangle {
                        radius: 10
                        color: parent.pressed ? root.accentTint : root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline
                    }

                    contentItem: RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12

                        Label {
                            text: modelData.label
                            color: root.colorTextPrimary
                            font.pixelSize: 13
                            Layout.fillWidth: true
                        }

                        Label {
                            text: modelData.width + " × " + modelData.height + " · " + modelData.dpi + " DPI"
                            color: root.colorTextSecondary
                            font.pixelSize: 11
                        }
                    }
                }
            }
        }
    }
}
