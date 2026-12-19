/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Auto-dismissing transient QML Layers Drawer (v1.0.0 Core UI).
 * Backed by KisLayersDrawerModel (thin wrapper over KisNodeModel).
 * Supports visibility, selection, drag-to-reorder, swipe-left quick actions
 * (Lock, Duplicate, Delete), Alpha Lock toggle, inline Blend Mode picker,
 * inline Opacity slider, and a "+" Smart Layer Menu.
 * Batch 17: scaffold (geometry, glass, grabber, header) lives in DrawerShell.
 */
DrawerShell {
    id: root

    property var layersModel: null

    title: qsTr("Layers")
    drawerWidth: 340
    compactHeightFraction: 0.7
    compactMaxHeight: 480
    tabletMaxHeight: 600

    visible: layersModel ? layersModel.drawerOpen : false
    onClosed: {
        if (root.layersModel && root.layersModel.drawerOpen) {
            root.layersModel.drawerOpen = false
        }
    }

    headerActions: RowLayout {
        spacing: 6

        // "+" Smart Layer Menu trigger
        Button {
                text: qsTr("+")
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Add Layer")
                onClicked: addLayerMenu.open()
                background: Rectangle {
                    radius: 10
                    color: parent.pressed ? Qt.darker(root.colorAccent, 1.15) : root.accentTint
                }
                contentItem: Label {
                    text: parent.text
                    color: root.colorTextPrimary
                    font.pixelSize: 20
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                Menu {
                    id: addLayerMenu
                    y: parent.height + 4

                    MenuItem { text: qsTr("Paint Layer");   onTriggered: if (root.layersModel) root.layersModel.addLayer("paint") }
                    MenuItem { text: qsTr("Group Layer");   onTriggered: if (root.layersModel) root.layersModel.addLayer("group") }
                    MenuSeparator {}
                    MenuItem { text: qsTr("Filter Layer");  onTriggered: if (root.layersModel) root.layersModel.addLayer("filter") }
                    MenuItem { text: qsTr("Vector Layer");  onTriggered: if (root.layersModel) root.layersModel.addLayer("vector") }
                    MenuItem { text: qsTr("Clone Layer");   onTriggered: if (root.layersModel) root.layersModel.addLayer("clone") }
                    MenuItem { text: qsTr("Colorize Mask"); onTriggered: if (root.layersModel) root.layersModel.addLayer("colorize") }
                    MenuSeparator {}
                    MenuItem { text: qsTr("Paint Mask");      onTriggered: if (root.layersModel) root.layersModel.addLayer("paint_mask") }
                    MenuItem { text: qsTr("Filter Mask");     onTriggered: if (root.layersModel) root.layersModel.addLayer("filter_mask") }
                    MenuItem { text: qsTr("Transform Mask");  onTriggered: if (root.layersModel) root.layersModel.addLayer("transform_mask") }
                }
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
                    color: parent.pressed ? AnimaTokens.controlFillStrong : "transparent"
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

            delegate: Item {
                id: rowContainer
                property bool expanded: model.active
                property bool quickActionsOpen: false
                property int dragStartY: 0
                property real swipeStartX: 0

                width: layersList.width
                height: expanded ? 148 : 60

                // Swipe-left revealed quick actions (Lock, Duplicate, Delete)
                Row {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 60
                    spacing: 4
                    visible: rowContainer.quickActionsOpen

                    Button {
                        width: 56
                        height: 60
                        text: model.locked ? qsTr("Unlock") : qsTr("Lock")
                        onClicked: {
                            if (root.layersModel) root.layersModel.toggleLock(index)
                            rowContainer.quickActionsOpen = false
                        }
                        background: Rectangle { radius: 10; color: AnimaTokens.trackBg }
                        contentItem: Label { text: parent.text; color: root.colorTextPrimary; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    }
                    Button {
                        width: 56
                        height: 60
                        text: qsTr("Dup")
                        onClicked: {
                            if (root.layersModel) root.layersModel.duplicateLayer(index)
                            rowContainer.quickActionsOpen = false
                        }
                        background: Rectangle { radius: 10; color: AnimaTokens.accentBlue }
                        contentItem: Label { text: parent.text; color: root.colorTextPrimary; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    }
                    Button {
                        width: 56
                        height: 60
                        text: qsTr("Del")
                        onClicked: {
                            if (root.layersModel) root.layersModel.deleteLayer(index)
                            rowContainer.quickActionsOpen = false
                        }
                        background: Rectangle { radius: 10; color: root.colorDanger }
                        contentItem: Label { text: parent.text; color: AnimaTokens.textPrimary; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                    }
                }

                Rectangle {
                    id: layerRow
                    width: parent.width
                    height: parent.height
                    x: rowContainer.quickActionsOpen ? -180 : 0
                    radius: AnimaTokens.radiusButton
                    color: model.active ? AnimaTokens.accentBlue : root.colorSurfaceCard
                    border.width: 1
                    border.color: model.active ? root.colorAccent : root.colorHairline

                    Behavior on x { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 4

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 8

                            Rectangle {
                                width: 40
                                height: 32
                                radius: 6
                                color: AnimaTokens.handleResting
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
                                    onPressed: (mouse) => { rowContainer.swipeStartX = mouse.x }
                                    onReleased: (mouse) => {
                                        const dx = mouse.x - rowContainer.swipeStartX
                                        if (dx < -36) {
                                            rowContainer.quickActionsOpen = true
                                        } else if (dx > 36) {
                                            rowContainer.quickActionsOpen = false
                                        } else if (root.layersModel) {
                                            root.layersModel.selectLayer(index)
                                        }
                                    }
                                }

                                // 2-finger swipe-right gesture toggles Alpha Lock directly
                                MultiPointTouchArea {
                                    anchors.fill: parent
                                    minimumTouchPoints: 2
                                    maximumTouchPoints: 2
                                    mouseEnabled: false
                                    property real startAvgX: 0
                                    touchPoints: [
                                        TouchPoint { id: tp1 },
                                        TouchPoint { id: tp2 }
                                    ]
                                    onPressed: {
                                        startAvgX = (tp1.x + tp2.x) * 0.5
                                    }
                                    onReleased: {
                                        const endAvgX = (tp1.x + tp2.x) * 0.5
                                        if (endAvgX - startAvgX > 48 && root.layersModel) {
                                            root.layersModel.toggleAlphaLock(index)
                                        }
                                    }
                                }
                            }

                            Button {
                                text: model.visible ? qsTr("👁") : qsTr("—")
                                implicitWidth: root.minTouch
                                implicitHeight: root.minTouch
                                Accessible.name: qsTr("Toggle layer visibility")
                                onClicked: if (root.layersModel) root.layersModel.toggleVisibility(index)
                                background: Rectangle { radius: 8; color: parent.pressed ? AnimaTokens.controlFillStrong : "transparent" }
                                contentItem: Label {
                                    text: parent.text
                                    color: model.visible ? root.colorTextPrimary : root.colorTextSecondary
                                    font.pixelSize: 15
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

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
                                    onPressed: (mouse) => { rowContainer.dragStartY = mouse.y }
                                    onReleased: (mouse) => {
                                        const delta = mouse.y - rowContainer.dragStartY
                                        const step = Math.round(delta / 60)
                                        if (step !== 0 && root.layersModel) {
                                            const target = Math.max(0, Math.min(layersList.count - 1, index + step))
                                            root.layersModel.moveLayer(index, target)
                                        }
                                    }
                                }
                            }
                        }

                        // Figma LayerRow Meta sub-label "Normal · 100%" (node I1:415;1:262,
                        // bound --text-secondary). Left-padded 48 to align under the layer
                        // name (thumbnail 40px + row spacing 8px).
                        Label {
                            visible: text.length > 0
                            text: model.blendMode
                                  ? model.blendMode + " · " + Math.round((model.opacity !== undefined ? model.opacity : 1) * 100) + "%"
                                  : ""
                            color: root.colorTextSecondary
                            font.pixelSize: 11
                            leftPadding: 48
                        }

                        // Expanded controls: inline Blend Mode picker + Alpha Lock + Opacity slider
                        RowLayout {
                            visible: rowContainer.expanded
                            Layout.fillWidth: true
                            spacing: 6

                            ComboBox {
                                Layout.fillWidth: true
                                implicitHeight: 44
                                model: root.layersModel ? root.layersModel.blendModes : ["Normal"]
                                onActivated: (idx) => {
                                    if (root.layersModel) {
                                        root.layersModel.setLayerBlendMode(index, textAt(idx))
                                    }
                                }
                            }

                            Button {
                                text: qsTr("α Lock")
                                implicitHeight: 44
                                onClicked: if (root.layersModel) root.layersModel.toggleAlphaLock(index)
                                background: Rectangle {
                                    radius: 8
                                    color: model.alphaLocked ? root.accentTintStrong : AnimaTokens.borderHairline
                                    border.width: 1
                                    border.color: model.alphaLocked ? root.colorAccent : root.colorHairline
                                }
                                contentItem: Label {
                                    text: parent.text
                                    color: root.colorTextPrimary
                                    font.pixelSize: 11
                                    leftPadding: 10
                                    rightPadding: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }

                            Button {
                                text: qsTr("α↧ Inherit")
                                implicitHeight: 44
                                Accessible.name: qsTr("Toggle inherit alpha")
                                onClicked: if (root.layersModel) root.layersModel.toggleInheritAlpha(index)
                                background: Rectangle {
                                    radius: 8
                                    color: model.inheritAlpha ? root.accentTintStrong : AnimaTokens.borderHairline
                                    border.width: 1
                                    border.color: model.inheritAlpha ? root.colorAccent : root.colorHairline
                                }
                                contentItem: Label {
                                    text: parent.text
                                    color: root.colorTextPrimary
                                    font.pixelSize: 11
                                    leftPadding: 10
                                    rightPadding: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }

                        RowLayout {
                            visible: rowContainer.expanded
                            Layout.fillWidth: true
                            spacing: 8

                            Label {
                                text: qsTr("Opacity")
                                color: root.colorTextSecondary
                                font.pixelSize: 11
                            }

                            CapsuleSlider {
                                Layout.fillWidth: true
                                from: 0.0
                                to: 1.0
                                stepSize: 0.01
                                value: model.opacity
                                implicitHeight: 44
                                Accessible.name: qsTr("Layer Opacity")
                                onMoved: if (root.layersModel) root.layersModel.setLayerOpacity(index, value)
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
