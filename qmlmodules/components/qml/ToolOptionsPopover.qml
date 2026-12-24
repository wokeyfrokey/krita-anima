/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Dynamic transient Tool Options popover (and phone bottom sheet < 600dp)
 * for non-brush tools: Shape, Gradient, Smart Patch, Assistant Editor,
 * Vector Path Edit, and Text.
 */
Popup {
    id: root

    property var toolOptionsFacade: null
    property var perspectiveFacade: null
    property real uiScale: 1.0
    readonly property bool isCompact: parent ? parent.width < 600 : false
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))

    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    visible: toolOptionsFacade ? toolOptionsFacade.popoverOpen : false
    modal: false
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    width: isCompact ? (parent ? parent.width : 360) : 340
    height: isCompact ? Math.min(420, parent ? parent.height * 0.6 : 400) : 380
    x: isCompact ? 0 : 120
    y: isCompact ? (parent ? parent.height - height : 0)
                 : (AnimaTokens.spaceLg + AnimaTokens.topBarHeight + AnimaTokens.spaceMd)
    padding: AnimaTokens.spaceLg

    onClosed: {
        if (root.toolOptionsFacade && root.toolOptionsFacade.popoverOpen) {
            root.toolOptionsFacade.dismiss()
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

    // Figma "Glass / Popover & Drawer": surface-popover #242426f0, corner 16,
    // blur 32 + shadow #00000073 offset (0,16) radius 40.
    background: GlassSurface {
        cornerRadius: AnimaTokens.radiusPopover
        surfaceColor: root.colorSurfacePopover
        shadowColor: AnimaTokens.popoverShadow
        shadowRadius: AnimaTokens.popoverShadowRadius
        shadowOffsetY: AnimaTokens.popoverShadowOffsetY
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: AnimaTokens.spaceMd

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

            Label {
                text: root.toolOptionsFacade ? root.toolOptionsFacade.activeToolTitle : qsTr("Tool Options")
                color: root.colorTextPrimary
                font.pixelSize: 15
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }

            Button {
                text: qsTr("×")
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Close Tool Options")
                onClicked: root.close()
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

        // Quick tool selector strip
        Flickable {
            Layout.fillWidth: true
            Layout.preferredHeight: root.minTouch
            contentWidth: toolStrip.implicitWidth
            clip: true

            RowLayout {
                id: toolStrip
                spacing: 6

                Repeater {
                    model: [
                        { id: "shape", label: qsTr("Shape") },
                        { id: "gradient", label: qsTr("Gradient") },
                        { id: "smart_patch", label: qsTr("Patch") },
                        { id: "assistant", label: qsTr("Assistant") },
                        { id: "vector_path", label: qsTr("Path") },
                        { id: "text", label: qsTr("Text") }
                    ]
                    delegate: Button {
                        readonly property bool active: root.toolOptionsFacade && root.toolOptionsFacade.activeToolId === modelData.id
                        implicitHeight: root.minTouch
                        implicitWidth: Math.max(root.minTouch, chipLabel.implicitWidth + 16)
                        onClicked: if (root.toolOptionsFacade) root.toolOptionsFacade.activeToolId = modelData.id
                        background: Rectangle {
                            radius: 10
                            color: parent.active ? root.accentTint : root.colorSurfaceCard
                            border.width: 1
                            border.color: parent.active ? root.colorAccent : root.colorHairline
                        }
                        contentItem: Label {
                            id: chipLabel
                            text: modelData.label
                            color: root.colorTextPrimary
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 8
            model: root.toolOptionsFacade ? root.toolOptionsFacade.options : []

            delegate: Item {
                width: ListView.view.width
                height: modelData.type === "slider" ? 68 : root.minTouch

                IosSwitch {
                    visible: modelData.type === "toggle"
                    anchors.fill: parent
                    text: modelData.label
                    checked: Boolean(modelData.value)
                    onToggled: if (root.toolOptionsFacade) root.toolOptionsFacade.updateOption(modelData.key, checked)
                }

                Button {
                    visible: modelData.type === "action"
                    anchors.fill: parent
                    text: modelData.label
                    onClicked: if (root.toolOptionsFacade) root.toolOptionsFacade.updateOption(modelData.key, true)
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
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                ColumnLayout {
                    visible: modelData.type === "slider"
                    anchors.fill: parent
                    spacing: 2

                    Label {
                        text: modelData.label
                        color: root.colorTextSecondary
                        font.pixelSize: 12
                    }

                    CapsuleSlider {
                        Layout.fillWidth: true
                        implicitHeight: root.minTouch
                        from: 0.0
                        to: 1.0
                        value: Number(modelData.value)
                        onMoved: if (root.toolOptionsFacade) root.toolOptionsFacade.updateOption(modelData.key, value)
                    }
                }
            }
        }

        // Perspective guides trigger (Batch 16)
        PillButton {
            Layout.fillWidth: true
            flat: true
            Layout.preferredHeight: root.minTouch
            text: qsTr("Perspective Guides…")
            onClicked: {
                if (root.perspectiveFacade) {
                    root.perspectiveFacade.popoverOpen = true
                }
                root.close()
            }
        }
    }
}
