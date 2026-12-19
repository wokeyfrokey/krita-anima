/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Adjustments / Filters popover + live bottom slider bar for v1.0.0 Core UI.
 * Includes explicit "Add as Filter Layer" non-destructive toggle.
 */
Item {
    id: root

    property var adjustmentsFacade: null
    property real uiScale: 1.0
    property int contextualBottomMargin: isCompact ? 76 : 20
    readonly property bool isCompact: width < 600
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    anchors.fill: parent

    Popup {
        id: listPopup
        visible: root.adjustmentsFacade ? root.adjustmentsFacade.popoverOpen : false
        modal: false
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        width: root.isCompact ? root.width : 300
        height: root.isCompact ? Math.min(440, root.height * 0.6) : 440
        x: root.isCompact ? 0 : 120
        y: root.isCompact ? root.height - height : 64
        padding: 12

        onClosed: {
            if (root.adjustmentsFacade && root.adjustmentsFacade.popoverOpen) {
                root.adjustmentsFacade.dismiss()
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
                NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.OutCubic }
                NumberAnimation { property: "scale"; from: 1.0; to: 0.94; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.OutCubic }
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
                            listPopup.close()
                        }
                    }
                }
            }

            Label {
                text: qsTr("Adjustments & Filters")
                color: root.colorTextPrimary
                font.pixelSize: 16
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 6
                model: root.adjustmentsFacade ? root.adjustmentsFacade.adjustments : []

                delegate: Button {
                    width: ListView.view.width
                    height: root.minTouch
                    text: modelData.label
                    onClicked: {
                        if (root.adjustmentsFacade) {
                            root.adjustmentsFacade.selectAdjustment(modelData.id)
                        }
                    }
                    background: Rectangle {
                        radius: 10
                        color: parent.pressed ? root.accentTint : root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline
                    }
                    contentItem: Label {
                        text: parent.text
                        color: root.colorTextPrimary
                        font.pixelSize: 13
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 12
                    }
                }
            }
        }
    }

    // Live bottom slider bar shown when an adjustment is active
    Rectangle {
        visible: root.adjustmentsFacade && root.adjustmentsFacade.activeAdjustmentId.length > 0
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.contextualBottomMargin
        Behavior on anchors.bottomMargin { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
        width: Math.min(parent.width - 24, 560)
        implicitHeight: adjCol.implicitHeight + 20
        height: implicitHeight
        radius: 18
        color: root.colorSurfacePopover
        border.width: 1
        border.color: root.colorHairline

        ColumnLayout {
            id: adjCol
            anchors.fill: parent
            anchors.margins: 10
            spacing: 6

            // Expanded (tablet/desktop): single header row
            RowLayout {
                visible: !root.isCompact
                Layout.fillWidth: true
                spacing: 8

                Label {
                    text: root.adjustmentsFacade ? root.adjustmentsFacade.activeAdjustmentLabel : ""
                    color: root.colorTextPrimary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    Layout.fillWidth: true
                }

                IosSwitch {
                    text: qsTr("Filter Layer")
                    implicitHeight: root.minTouch
                    checked: root.adjustmentsFacade ? root.adjustmentsFacade.addAsFilterLayer : true
                    onToggled: if (root.adjustmentsFacade) root.adjustmentsFacade.addAsFilterLayer = checked
                }

                PillButton {
                    text: qsTr("Cancel")
                    implicitHeight: root.minTouch
                    onClicked: if (root.adjustmentsFacade) root.adjustmentsFacade.cancelActiveAdjustment()
                }

                Button {
                    text: qsTr("Apply")
                    implicitHeight: root.minTouch
                    onClicked: if (root.adjustmentsFacade) root.adjustmentsFacade.applyActiveAdjustment()
                    background: Rectangle {
                        radius: 10
                        color: root.colorAccent
                    }
                    contentItem: Label {
                        text: parent.text
                        color: root.colorTextPrimary
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 12
                        rightPadding: 12
                    }
                }
            }

            // Compact (phone < 600dp): Row 1 = Label + Filter Layer
            RowLayout {
                visible: root.isCompact
                Layout.fillWidth: true
                spacing: 8

                Label {
                    text: root.adjustmentsFacade ? root.adjustmentsFacade.activeAdjustmentLabel : ""
                    color: root.colorTextPrimary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                IosSwitch {
                    text: qsTr("Filter Layer")
                    implicitHeight: root.minTouch
                    checked: root.adjustmentsFacade ? root.adjustmentsFacade.addAsFilterLayer : true
                    onToggled: if (root.adjustmentsFacade) root.adjustmentsFacade.addAsFilterLayer = checked
                }
            }

            // Compact (phone < 600dp): Row 2 = Cancel + Apply
            RowLayout {
                visible: root.isCompact
                Layout.fillWidth: true
                spacing: 8

                PillButton {
                    Layout.fillWidth: true
                    text: qsTr("Cancel")
                    implicitHeight: root.minTouch
                    onClicked: if (root.adjustmentsFacade) root.adjustmentsFacade.cancelActiveAdjustment()
                }

                Button {
                    Layout.fillWidth: true
                    text: qsTr("Apply")
                    implicitHeight: root.minTouch
                    onClicked: if (root.adjustmentsFacade) root.adjustmentsFacade.applyActiveAdjustment()
                    background: Rectangle {
                        radius: 10
                        color: root.colorAccent
                    }
                    contentItem: Label {
                        text: parent.text
                        color: root.colorTextPrimary
                        font.pixelSize: 13
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            CapsuleSlider {
                Layout.fillWidth: true
                from: 0.0
                to: 1.0
                value: root.adjustmentsFacade ? root.adjustmentsFacade.intensity : 0.5
                implicitHeight: root.minTouch
                onMoved: if (root.adjustmentsFacade) root.adjustmentsFacade.intensity = value
            }
        }
    }
}
