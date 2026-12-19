/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * All-pages dialogue/script manager drawer (v2.0.0 Comic Mode, Batch 16).
 * Right-edge 280dp collapsible drawer on tablet/desktop, swipe-down bottom
 * sheet on phone (< 600dp). Backed by KisComicDialogueModel — filtered to
 * SVG text/balloon nodes (svgtexttool). Header: Dialogue title, Page | Script
 * toggle pill, LTR/RTL sort indicator, + Balloon. Body: ordered editable
 * dialogue cards. Footer: quick-style bar (Dialogue/Shout/Caption/SFX) and a
 * font-size stepper. Mutually exclusive with LayersDrawer and
 * ComicPagesDrawer (shell-enforced).
 */
Popup {
    id: root

    property var comicDialogueModel: null
    property real uiScale: 1.0
    readonly property bool isCompact: parent ? parent.width < 600 : false
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    //! Accent-derived press/active tints (computed, never literal hex).
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    visible: comicDialogueModel ? comicDialogueModel.drawerOpen : false
    modal: false
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    width: isCompact ? (parent ? parent.width : 360) : 280
    height: isCompact ? Math.min(480, parent ? parent.height * 0.65 : 440)
                      : Math.min(600, parent ? parent.height - 96 : 560)
    x: isCompact ? 0 : (parent ? parent.width - width - 16 : 0)
    y: isCompact ? (parent ? parent.height - height : 0) : 64
    padding: 12

    onClosed: {
        if (root.comicDialogueModel && root.comicDialogueModel.drawerOpen) {
            root.comicDialogueModel.dismiss()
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
                text: qsTr("Dialogue")
                color: root.colorTextPrimary
                font.pixelSize: 16
                font.weight: Font.DemiBold
            }

            // Page | Script view toggle pill
            Button {
                implicitWidth: Math.max(root.minTouch, viewLbl.implicitWidth + 16)
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Toggle page or script view")
                onClicked: {
                    if (root.comicDialogueModel) {
                        root.comicDialogueModel.viewMode
                            = root.comicDialogueModel.viewMode === "page" ? "script" : "page"
                    }
                }
                background: Rectangle {
                    radius: 14
                    color: AnimaTokens.borderHairline
                    border.width: 1
                    border.color: root.colorHairline
                }
                contentItem: Label {
                    id: viewLbl
                    text: root.comicDialogueModel && root.comicDialogueModel.viewMode === "script"
                          ? qsTr("Script") : qsTr("Page")
                    color: root.colorTextPrimary
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            // LTR | RTL sort indicator (flips with the pages reading order)
                Button {
                implicitWidth: Math.max(root.minTouch, sortLbl.implicitWidth + 12)
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Toggle sort direction")
                onClicked: if (root.comicDialogueModel) root.comicDialogueModel.toggleReadingOrder()
                background: Rectangle {
                    radius: 14
                    color: root.comicDialogueModel && root.comicDialogueModel.readingOrder === "rtl"
                           ? root.accentTint : "transparent"
                }
                contentItem: Label {
                    id: sortLbl
                    text: root.comicDialogueModel && root.comicDialogueModel.readingOrder === "rtl"
                          ? qsTr("◂") : qsTr("▸")
                    color: root.colorTextSecondary
                    font.pixelSize: 14
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Item { Layout.fillWidth: true }

            // + Balloon
            Button {
                implicitWidth: Math.max(root.minTouch, addLbl.implicitWidth + 14)
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Add balloon")
                onClicked: if (root.comicDialogueModel) root.comicDialogueModel.addBalloon("")
                background: Rectangle {
                    radius: 10
                    color: parent.pressed ? Qt.darker(root.colorAccent, 1.15) : root.accentTint
                }
                contentItem: Label {
                    id: addLbl
                    text: qsTr("+ Balloon")
                    color: root.colorTextPrimary
                    font.pixelSize: 12
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }

        // Ordered dialogue cards (svgtexttool / balloon nodes only)
        Flickable {
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: entryColumn.height + entryColumn.y * 2
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: entryColumn
                width: parent.width
                spacing: 8

                Repeater {
                    model: root.comicDialogueModel ? root.comicDialogueModel.entries : []

                    delegate: Rectangle {
                        id: entryCard
                        required property int index
                        required property var modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: entryCol.implicitHeight + 16
                        radius: 12
                        color: AnimaTokens.cardBg
                        border.width: 1
                        border.color: root.comicDialogueModel
                                      && root.comicDialogueModel.viewMode === "page"
                                      && entryCard.index % 3 === 0
                                      ? root.colorAccent : root.colorHairline
                        Accessible.name: qsTr("Dialogue entry %1").arg(entryCard.modelData.number)

                        ColumnLayout {
                            id: entryCol
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 8
                            spacing: 4

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Label {
                                    text: "#" + String(entryCard.modelData.number).padStart(2, "0")
                                          + " " + entryCard.modelData.kind
                                          + (root.comicDialogueModel
                                             && root.comicDialogueModel.viewMode === "page"
                                             ? " · P" + entryCard.modelData.page : "")
                                    color: root.colorAccent
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }

                                Item { Layout.fillWidth: true }

                                Button {
                                    implicitWidth: root.minTouch
                                    implicitHeight: root.minTouch
                                    Accessible.name: qsTr("Delete dialogue entry %1")
                                        .arg(entryCard.modelData.number)
                                    onClicked: if (root.comicDialogueModel)
                                                   root.comicDialogueModel.removeEntry(entryCard.index)
                                    background: Rectangle {
                                        radius: 8
                                        color: parent.pressed ? AnimaTokens.danger : "transparent"
                                    }
                                    contentItem: Label {
                                        text: qsTr("×")
                                        color: AnimaTokens.danger
                                        font.pixelSize: 15
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }
                            }

                            // Inline editable text
                            TextField {
                                Layout.fillWidth: true
                                Layout.preferredHeight: root.minTouch
                                text: entryCard.modelData.text
                                placeholderText: qsTr("Balloon text…")
                                color: root.colorTextPrimary
                                font.pixelSize: Math.max(12, root.comicDialogueModel
                                                         ? root.comicDialogueModel.fontSize - 4 : 12)
                                background: Rectangle {
                                    radius: 8
                                    color: AnimaTokens.controlFill
                                    border.width: parent.activeFocus ? 1 : 0
                                    border.color: root.colorAccent
                                }
                                onEditingFinished: if (root.comicDialogueModel)
                                                       root.comicDialogueModel
                                                           .setEntryText(entryCard.index, text)
                            }
                        }
                    }
                }
            }
        }

        // Quick-style bar + font-size stepper
        RowLayout {
            Layout.fillWidth: true
            spacing: 4

            Repeater {
                model: [qsTr("Dialogue"), qsTr("Shout"), qsTr("Caption"), qsTr("SFX")]
                delegate: Button {
                    required property int index
                    required property var modelData
                    Layout.preferredWidth: Math.max(root.minTouch, styleLbl.implicitWidth + 12)
                    implicitHeight: root.minTouch
                    Accessible.name: qsTr("Add %1 balloon").arg(modelData)
                    onClicked: if (root.comicDialogueModel)
                                   root.comicDialogueModel.addBalloon(modelData)
                    background: Rectangle {
                        radius: 12
                        color: parent.pressed ? root.accentTint : AnimaTokens.borderHairline
                    }
                    contentItem: Label {
                        id: styleLbl
                        text: modelData
                        color: root.colorTextPrimary
                        font.pixelSize: 11
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Item { Layout.fillWidth: true }

            RowLayout {
                spacing: 2
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    Accessible.name: qsTr("Decrease balloon font size")
                    onClicked: if (root.comicDialogueModel)
                                   root.comicDialogueModel.stepFontSize(-2)
                    background: Rectangle {
                        radius: 10
                        color: parent.pressed ? root.accentTint : AnimaTokens.borderHairline
                    }
                    contentItem: Label {
                        text: qsTr("A−")
                        color: root.colorTextPrimary
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
                Label {
                    text: root.comicDialogueModel ? String(root.comicDialogueModel.fontSize) : ""
                    color: root.colorTextSecondary
                    font.pixelSize: 11
                    horizontalAlignment: Text.AlignHCenter
                }
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    Accessible.name: qsTr("Increase balloon font size")
                    onClicked: if (root.comicDialogueModel)
                                   root.comicDialogueModel.stepFontSize(2)
                    background: Rectangle {
                        radius: 10
                        color: parent.pressed ? root.accentTint : AnimaTokens.borderHairline
                    }
                    contentItem: Label {
                        text: qsTr("A+")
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
