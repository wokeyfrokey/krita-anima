/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * All-pages dialogue/script manager drawer (v2.0.0 Comic Mode, Batch 16).
 * Backed by KisComicDialogueModel — filtered to SVG text/balloon nodes
 * (svgtexttool). Header: Dialogue title, Page | Script toggle pill, LTR/RTL
 * sort indicator, + Balloon. Body: ordered editable dialogue cards. Footer:
 * quick-style bar (Dialogue/Shout/Caption/SFX) and a font-size stepper.
 * Mutually exclusive with LayersDrawer and ComicPagesDrawer (shell-enforced).
 * Batch 17: drawer scaffold comes from DrawerShell; the sort indicator is the
 * compact variant of the shared ReadingOrderToggle.
 */
DrawerShell {
    id: root

    property var comicDialogueModel: null

    title: qsTr("Dialogue")
    drawerWidth: 280
    compactHeightFraction: 0.65
    compactMaxHeight: 480
    tabletMaxHeight: 600

    visible: comicDialogueModel ? comicDialogueModel.drawerOpen : false
    onClosed: {
        if (root.comicDialogueModel && root.comicDialogueModel.drawerOpen) {
            root.comicDialogueModel.dismiss()
        }
    }

    headerActions: RowLayout {
        spacing: 6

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

        // LTR | RTL sort indicator (compact arrow variant)
        ReadingOrderToggle {
            model: root.comicDialogueModel
            compact: true
            uiScale: root.uiScale
        }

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
                    Layout.preferredHeight: Math.max(52, entryCol.implicitHeight + 16)
                    implicitHeight: entryCol.implicitHeight + 16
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
