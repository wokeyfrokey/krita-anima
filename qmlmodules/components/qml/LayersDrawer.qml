/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Auto-dismissing transient QML Layers Drawer for Phase 2 MVP.
 * Backed by KisLayersDrawerModel (thin wrapper over KisNodeModel).
 * Tokens mirror krita-anima-figma/tokens/kis-theme-tokens.json.
 */
Popup {
    id: root

    property var layersModel: null
    readonly property bool isCompact: parent ? parent.width < 600 : false
    readonly property int minTouch: 44
    readonly property color colorSurfacePopover: "#E61C1C22"
    readonly property color colorSurfaceCard: "#F22A2A32"
    readonly property color colorHairline: "#1AFFFFFF"
    readonly property color colorTextPrimary: "#F4F4F8"
    readonly property color colorTextSecondary: "#A9ABB8"
    readonly property color colorAccent: "#4DA3FF"

    visible: layersModel ? layersModel.drawerOpen : false
    modal: false
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    width: isCompact ? (parent ? parent.width : 360) : 320
    height: isCompact ? Math.min(460, parent ? parent.height * 0.65 : 420)
                      : Math.min(560, parent ? parent.height - 96 : 520)
    x: isCompact ? 0 : (parent ? parent.width - width - 16 : 0)
    y: isCompact ? (parent ? parent.height - height : 0) : 64
    padding: 12

    onClosed: {
        if (root.layersModel && root.layersModel.drawerOpen) {
            root.layersModel.drawerOpen = false
        }
    }

    background: Rectangle {
        radius: 18
        color: root.colorSurfacePopover
        border.width: 1
        border.color: root.colorHairline
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        RowLayout {
            Layout.fillWidth: true

            Label {
                text: qsTr("Layers")
                color: root.colorTextPrimary
                font.pixelSize: 16
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }

            Button {
                text: qsTr("×")
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Close Layers")
                onClicked: {
                    if (root.layersModel) {
                        root.layersModel.dismissOnCanvasTouch()
                    }
                    root.close()
                }
                background: Rectangle {
                    radius: 10
                    color: parent.pressed ? "#33FFFFFF" : "transparent"
                }
                contentItem: Label {
                    text: parent.text
                    color: root.colorTextPrimary
                    font.pixelSize: 18
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        ListView {
            id: layersList
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            model: root.layersModel

            delegate: Rectangle {
                id: layerRow
                property bool expanded: model.active
                property int dragStartY: 0

                width: layersList.width
                height: expanded ? 104 : 60
                radius: 12
                color: model.active ? "#384DA3FF" : root.colorSurfaceCard
                border.width: 1
                border.color: model.active ? root.colorAccent : root.colorHairline

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 8
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        // Thumbnail preview placeholder (bound via async provider in host)
                        Rectangle {
                            width: 44
                            height: 44
                            radius: 6
                            color: "#1B1B22"
                            border.width: 1
                            border.color: root.colorHairline
                        }

                        Label {
                            text: model.name
                            color: root.colorTextPrimary
                            font.pixelSize: 13
                            elide: Text.ElideRight
                            Layout.fillWidth: true

                            MouseArea {
                                anchors.fill: parent
                                onClicked: {
                                    if (root.layersModel) {
                                        root.layersModel.selectLayer(index)
                                    }
                                }
                            }
                        }

                        // Visibility toggle (>= 44dp)
                        Button {
                            text: model.visible ? qsTr("👁") : qsTr("—")
                            implicitWidth: root.minTouch
                            implicitHeight: root.minTouch
                            Accessible.name: qsTr("Toggle layer visibility")
                            onClicked: {
                                if (root.layersModel) {
                                    root.layersModel.toggleVisibility(index)
                                }
                            }
                            background: Rectangle {
                                radius: 8
                                color: parent.pressed ? "#33FFFFFF" : "transparent"
                            }
                            contentItem: Label {
                                text: parent.text
                                color: model.visible ? root.colorTextPrimary : root.colorTextSecondary
                                font.pixelSize: 15
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }

                        // Drag-to-reorder handle (>= 44dp)
                        Item {
                            width: root.minTouch
                            height: root.minTouch

                            Label {
                                anchors.centerIn: parent
                                text: "≡"
                                color: root.colorTextSecondary
                                font.pixelSize: 18
                            }

                            MouseArea {
                                anchors.fill: parent
                                onPressed: (mouse) => { layerRow.dragStartY = mouse.y }
                                onReleased: (mouse) => {
                                    const delta = mouse.y - layerRow.dragStartY
                                    const step = Math.round(delta / 60)
                                    if (step !== 0 && root.layersModel) {
                                        const target = Math.max(0, Math.min(layersList.count - 1, index + step))
                                        root.layersModel.moveLayer(index, target)
                                    }
                                }
                            }
                        }
                    }

                    // Inline opacity slider on active layer
                    RowLayout {
                        visible: layerRow.expanded
                        Layout.fillWidth: true
                        spacing: 8

                        Label {
                            text: qsTr("Opacity")
                            color: root.colorTextSecondary
                            font.pixelSize: 11
                        }

                        Slider {
                            Layout.fillWidth: true
                            from: 0.0
                            to: 1.0
                            stepSize: 0.01
                            value: model.opacity
                            implicitHeight: 36
                            Accessible.name: qsTr("Layer Opacity")
                            onMoved: {
                                if (root.layersModel) {
                                    root.layersModel.setLayerOpacity(index, value)
                                }
                            }
                        }

                        Label {
                            text: Math.round(model.opacity * 100) + "%"
                            color: root.colorTextPrimary
                            font.pixelSize: 11
                            Layout.preferredWidth: 34
                            horizontalAlignment: Text.AlignRight
                        }
                    }
                }
            }
        }
    }
}
