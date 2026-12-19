/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Multi-page .kra stack manager drawer (v2.0.0 Comic Mode, Batch 16).
 * Right-edge 280dp collapsible drawer on tablet/desktop, swipe-down bottom
 * sheet on phone (< 600dp). Backed by KisComicPagesModel: live thumbnail
 * slots, LTR/RTL reading-order toggle, spread bracket indicator,
 * drag-to-reorder handle, and >= 44dp Page / Duplicate / Delete actions.
 * Mutually exclusive with LayersDrawer and ComicDialogueDrawer (shell-enforced).
 */
Popup {
    id: root

    property var comicPagesModel: null
    property real uiScale: 1.0
    readonly property bool isCompact: parent ? parent.width < 600 : false
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property int rowHeight: Math.max(56, Math.round(64 * uiScale))
    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    //! Accent-derived press/active tints (computed, never literal hex).
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    visible: comicPagesModel ? comicPagesModel.drawerOpen : false
    modal: false
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    width: isCompact ? (parent ? parent.width : 360) : 280
    height: isCompact ? Math.min(440, parent ? parent.height * 0.6 : 400)
                      : Math.min(560, parent ? parent.height - 96 : 520)
    x: isCompact ? 0 : (parent ? parent.width - width - 16 : 0)
    y: isCompact ? (parent ? parent.height - height : 0) : 64
    padding: 12

    onClosed: {
        if (root.comicPagesModel && root.comicPagesModel.drawerOpen) {
            root.comicPagesModel.dismiss()
        }
    }

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 0.94; to: 1.0; duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic }
        }
    }
    exit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.InCubic }
            NumberAnimation { property: "scale"; from: 1.0; to: 0.94; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.InCubic }
        }
    }

    background: GlassSurface { radius: 18 }

    ColumnLayout {
        anchors.fill: parent
        spacing: 8

        // Compact phone swipe-down dismiss handle
        Rectangle {
            visible: root.isCompact
            Layout.alignment: Qt.AlignHCenter
            width: 40
            height: 4
            radius: 2
            color: AnimaTokens.controlFillStrong

            MouseArea {
                anchors.fill: parent
                anchors.margins: -12
                property real startY: 0
                onPressed: (mouse) => { startY = mouse.y }
                onReleased: (mouse) => {
                    if (mouse.y - startY > 40) {
                        root.close()
                    }
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Label {
                text: qsTr("Pages")
                color: root.colorTextPrimary
                font.pixelSize: 16
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }

            // LTR | RTL reading-order toggle
            Button {
                implicitWidth: Math.max(root.minTouch, orderLbl.implicitWidth + 16)
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Toggle reading order")
                onClicked: if (root.comicPagesModel) root.comicPagesModel.toggleReadingOrder()
                background: Rectangle {
                    radius: 14
                    color: root.comicPagesModel && root.comicPagesModel.readingOrder === "rtl"
                           ? root.accentTint : AnimaTokens.borderHairline
                    border.width: 1
                    border.color: root.colorHairline
                }
                contentItem: Label {
                    id: orderLbl
                    text: root.comicPagesModel && root.comicPagesModel.readingOrder === "rtl"
                          ? qsTr("RTL ◂▸") : qsTr("LTR ▸◂")
                    color: root.colorTextPrimary
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        // Page stack
        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: pageColumn.height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: pageColumn
                width: parent.width
                spacing: 6

                Repeater {
                    model: root.comicPagesModel ? root.comicPagesModel.pages : []

                    delegate: RowLayout {
                        id: pageRow
                        required property int index
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: root.rowHeight
                        spacing: 6

                        // Drag-to-reorder handle (>= 44dp hit target)
                        Rectangle {
                            Layout.preferredWidth: root.minTouch
                            Layout.preferredHeight: root.minTouch
                            radius: 10
                            color: reorderArea.pressed ? root.accentTint : "transparent"
                            Label {
                                anchors.centerIn: parent
                                text: qsTr("≡")
                                color: root.colorTextSecondary
                                font.pixelSize: 16
                            }
                            MouseArea {
                                id: reorderArea
                                anchors.fill: parent
                                Accessible.name: qsTr("Drag to reorder page")
                                property real lastY: 0
                                onPressed: (mouse) => { lastY = mouse.y }
                                onPositionChanged: (mouse) => {
                                    const dy = mouse.y - lastY
                                    if (Math.abs(dy) < 40 || !root.comicPagesModel) return
                                    const count = root.comicPagesModel.pages.length
                                    const to = pageRow.index + (dy > 0 ? 1 : -1)
                                    if (to >= 0 && to < count) {
                                        root.comicPagesModel.movePage(pageRow.index, to)
                                    }
                                    lastY = mouse.y
                                }
                            }
                        }

                        // Live thumbnail slot
                        Rectangle {
                            Layout.preferredWidth: 40
                            Layout.preferredHeight: Math.round(40 * 1.4)
                            Layout.alignment: Qt.AlignVCenter
                            radius: 4
                            color: AnimaTokens.controlFill
                            border.width: 1
                            border.color: pageRow.modelData.active ? root.colorAccent : root.colorHairline
                            Label {
                                anchors.centerIn: parent
                                text: String(pageRow.modelData.panelCount || 1)
                                color: root.colorTextSecondary
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }
                            // Spread bracket indicator
                            Rectangle {
                                visible: Boolean(pageRow.modelData.spread)
                                anchors.right: parent.right
                                anchors.rightMargin: -3
                                anchors.verticalCenter: parent.verticalCenter
                                width: 6
                                height: parent.height * 0.7
                                radius: 3
                                color: root.colorAccent
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignVCenter
                            spacing: 1

                            Label {
                                text: pageRow.modelData.label
                                color: pageRow.modelData.active ? root.colorTextPrimary : root.colorTextSecondary
                                font.pixelSize: 13
                                font.weight: pageRow.modelData.active ? Font.DemiBold : Font.Normal
                            }
                            Label {
                                visible: Boolean(pageRow.modelData.spread)
                                text: qsTr("◫ Double spread")
                                color: root.colorAccent
                                font.pixelSize: 10
                            }
                        }

                        // Row select (44dp min)
                        Button {
                            Layout.preferredWidth: root.minTouch
                            Layout.preferredHeight: root.minTouch
                            flat: true
                            Accessible.name: qsTr("Go to page %1").arg(pageRow.index + 1)
                            onClicked: if (root.comicPagesModel) root.comicPagesModel.selectPage(pageRow.index)
                            background: Rectangle {
                                radius: 8
                                color: pageRow.modelData.active ? root.accentTint : "transparent"
                            }
                            contentItem: Label {
                                text: pageRow.modelData.active ? qsTr("●") : qsTr("○")
                                color: pageRow.modelData.active ? root.colorAccent : root.colorTextSecondary
                                font.pixelSize: 14
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                }
            }
        }

        // Page actions
        RowLayout {
            Layout.fillWidth: true
            spacing: 6

            Button {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("+ Page")
                Accessible.name: qsTr("Add page")
                onClicked: if (root.comicPagesModel) root.comicPagesModel.addPage()
                background: Rectangle {
                    radius: 10
                    color: parent.pressed ? Qt.darker(root.colorAccent, 1.15) : root.accentTint
                }
                contentItem: Label {
                    text: parent.text
                    color: root.colorTextPrimary
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Button {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Duplicate")
                Accessible.name: qsTr("Duplicate current page")
                onClicked: if (root.comicPagesModel) root.comicPagesModel.duplicateCurrentPage()
                background: Rectangle {
                    radius: 10
                    color: parent.pressed ? root.accentTint : AnimaTokens.borderHairline
                }
                contentItem: Label {
                    text: parent.text
                    color: root.colorTextPrimary
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Button {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Delete")
                Accessible.name: qsTr("Delete current page")
                enabled: root.comicPagesModel ? root.comicPagesModel.pages.length > 1 : false
                onClicked: if (root.comicPagesModel) root.comicPagesModel.deleteCurrentPage()
                background: Rectangle {
                    radius: 10
                    color: parent.pressed ? AnimaTokens.danger : AnimaTokens.borderHairline
                }
                contentItem: Label {
                    text: parent.text
                    color: parent.enabled ? AnimaTokens.danger : root.colorTextSecondary
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }
}
