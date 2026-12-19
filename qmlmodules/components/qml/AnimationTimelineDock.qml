/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Collapsible touch-first Filmstrip Timeline dock for v2.0.0 Animation Mode.
 * Hosts transport controls, swipeable keyframe filmstrip with hold-frame
 * stretch indicators, Onion Skin popover, and Export wired to KisLegacyDialogBridge.
 */
Rectangle {
    id: root

    property var timelineFacade: null
    property var legacyDialogBridge: null
    property real uiScale: 1.0
    readonly property bool isCompact: width < 600
    readonly property bool isCollapsed: timelineFacade ? timelineFacade.collapsed : false
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))

    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)
    readonly property color accentTintHold: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.4)

    height: Math.max(isCollapsed ? 52 : 120, Math.round((isCollapsed ? 58 : (isCompact ? 136 : 148)) * uiScale))
    radius: 18
    color: colorSurfacePopover
    border.width: 1
    border.color: colorHairline

    Behavior on height { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 8
        spacing: 6

        // Transport bar
        Flickable {
            Layout.fillWidth: true
            Layout.preferredHeight: root.minTouch
            contentWidth: transportRow.implicitWidth
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            RowLayout {
                id: transportRow
                spacing: 4

                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Previous Frame")
                    text: qsTr("⏮")
                    Accessible.name: qsTr("Previous Frame")
                    onClicked: if (root.timelineFacade) root.timelineFacade.prevFrame()
                    background: Rectangle { radius: 10; color: parent.pressed ? root.accentTint : (parent.hovered ? AnimaTokens.borderHairline : "transparent") }
                    contentItem: Label { text: parent.text; color: root.colorTextPrimary; font.pixelSize: 16; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Play / Pause (Space)")
                    text: (root.timelineFacade && root.timelineFacade.playing) ? qsTr("⏸") : qsTr("▶")
                    Accessible.name: qsTr("Play or Pause")
                    onClicked: if (root.timelineFacade) root.timelineFacade.togglePlay()
                    background: Rectangle { radius: 12; color: parent.hovered ? Qt.lighter(root.colorAccent, 1.1) : root.colorAccent }
                    contentItem: Label { text: parent.text; color: root.colorTextPrimary; font.pixelSize: 16; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Next Frame")
                    text: qsTr("⏭")
                    Accessible.name: qsTr("Next Frame")
                    onClicked: if (root.timelineFacade) root.timelineFacade.nextFrame()
                    background: Rectangle { radius: 10; color: parent.pressed ? root.accentTint : (parent.hovered ? AnimaTokens.borderHairline : "transparent") }
                    contentItem: Label { text: parent.text; color: root.colorTextPrimary; font.pixelSize: 16; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Loop Playback")
                    text: qsTr("↻")
                    Accessible.name: qsTr("Loop Playback")
                    onClicked: if (root.timelineFacade) root.timelineFacade.looping = !root.timelineFacade.looping
                    background: Rectangle {
                        radius: 10
                        color: (root.timelineFacade && root.timelineFacade.looping) ? root.accentTint : (parent.hovered ? AnimaTokens.borderHairline : "transparent")
                    }
                    contentItem: Label { text: parent.text; color: root.colorTextPrimary; font.pixelSize: 16; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    implicitHeight: root.minTouch
                    implicitWidth: 64
                    text: (root.timelineFacade ? root.timelineFacade.fps : 12) + " FPS"
                    onClicked: if (root.timelineFacade) root.timelineFacade.cycleFps()
                    background: Rectangle {
                        radius: 10
                        color: root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline
                    }
                    contentItem: Label { text: parent.text; color: root.colorTextPrimary; font.pixelSize: 11; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, blankLbl.implicitWidth + 16)
                    onClicked: if (root.timelineFacade) root.timelineFacade.addBlankFrame()
                    background: Rectangle { radius: 10; color: parent.pressed ? root.accentTint : AnimaTokens.borderHairline }
                    contentItem: Label { id: blankLbl; text: qsTr("+ Frame"); color: root.colorTextPrimary; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, dupLbl.implicitWidth + 16)
                    onClicked: if (root.timelineFacade) root.timelineFacade.duplicateCurrentFrame()
                    background: Rectangle { radius: 10; color: parent.pressed ? root.accentTint : AnimaTokens.borderHairline }
                    contentItem: Label { id: dupLbl; text: qsTr("Dup"); color: root.colorTextPrimary; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, delLbl.implicitWidth + 16)
                    enabled: root.timelineFacade ? root.timelineFacade.frames.length > 1 : false
                    Accessible.name: qsTr("Delete current frame")
                    onClicked: if (root.timelineFacade) root.timelineFacade.deleteCurrentFrame()
                    background: Rectangle { radius: 10; color: parent.pressed ? root.accentTint : AnimaTokens.borderHairline }
                    contentItem: Label { id: delLbl; text: qsTr("⌫"); color: parent.enabled ? root.colorTextPrimary : root.colorTextSecondary; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, onionLbl.implicitWidth + 16)
                    onClicked: if (root.timelineFacade) root.timelineFacade.toggleOnionSkinPopover()
                    background: Rectangle {
                        radius: 10
                        color: (root.timelineFacade && root.timelineFacade.onionSkinEnabled) ? root.accentTint : AnimaTokens.borderHairline
                        border.width: 1
                        border.color: (root.timelineFacade && root.timelineFacade.onionSkinEnabled) ? root.colorAccent : root.colorHairline
                    }
                    contentItem: Label { id: onionLbl; text: qsTr("Onion"); color: root.colorTextPrimary; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, exportLbl.implicitWidth + 16)
                    onClicked: if (root.legacyDialogBridge) root.legacyDialogBridge.openAnimationRenderer()
                    background: Rectangle { radius: 10; color: root.colorSurfaceCard; border.width: 1; border.color: root.colorHairline }
                    contentItem: Label { id: exportLbl; text: qsTr("Export"); color: root.colorTextPrimary; font.pixelSize: 12; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }

                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    text: root.isCollapsed ? qsTr("▴") : qsTr("▾")
                    Accessible.name: qsTr("Collapse Timeline")
                    onClicked: if (root.timelineFacade) root.timelineFacade.collapsed = !root.timelineFacade.collapsed
                    background: Rectangle { radius: 10; color: "transparent" }
                    contentItem: Label { text: parent.text; color: root.colorTextSecondary; font.pixelSize: 16; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
                }
            }
        }

        // Swipeable horizontal keyframe filmstrip
        ListView {
            visible: !root.isCollapsed
            Layout.fillWidth: true
            Layout.fillHeight: true
            orientation: ListView.Horizontal
            clip: true
            spacing: 6
            model: root.timelineFacade ? root.timelineFacade.frames : []

            delegate: Rectangle {
                readonly property bool isCurrent: root.timelineFacade && root.timelineFacade.currentFrame === modelData.index
                width: modelData.isKey ? 68 : 48
                height: ListView.view.height
                radius: 10
                color: isCurrent ? root.accentTint : root.colorSurfaceCard
                border.width: isCurrent ? 2 : 1
                border.color: isCurrent ? root.colorAccent : root.colorHairline

                // Active playhead top marker
                Rectangle {
                    visible: isCurrent
                    anchors.top: parent.top
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 18
                    height: 4
                    radius: 2
                    color: root.colorAccent
                }

                // Hold-frame stretch bar
                Rectangle {
                    visible: modelData.holdSpan > 1
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.margins: 6
                    height: 4
                    radius: 2
                    color: root.accentTintHold
                }

                Label {
                    anchors.centerIn: parent
                    text: modelData.label
                    color: modelData.isKey ? root.colorTextPrimary : root.colorTextSecondary
                    font.pixelSize: 13
                    font.weight: modelData.isKey ? Font.DemiBold : Font.Normal
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: if (root.timelineFacade) root.timelineFacade.currentFrame = modelData.index
                }
            }
        }
    }

    // Onion Skin configuration popover
    Popup {
        id: onionPopup
        visible: root.timelineFacade ? root.timelineFacade.onionSkinOpen : false
        width: Math.min(300, root.width - 16)
        height: 290
        x: Math.max(8, Math.min(root.width - width - 8, root.width * 0.5 - width * 0.5))
        y: -height - 8
        padding: 12
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        onClosed: {
            if (root.timelineFacade && root.timelineFacade.onionSkinOpen) {
                root.timelineFacade.onionSkinOpen = false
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

        background: GlassSurface { radius: 16 }

        ColumnLayout {
            anchors.fill: parent
            spacing: 6

            IosSwitch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Onion Skin")
                checked: root.timelineFacade ? root.timelineFacade.onionSkinEnabled : true
                onToggled: if (root.timelineFacade) root.timelineFacade.onionSkinEnabled = checked
            }

            IosSwitch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Color Tint (Past / Future)")
                checked: root.timelineFacade ? root.timelineFacade.onionTintEnabled : true
                onToggled: if (root.timelineFacade) root.timelineFacade.onionTintEnabled = checked
            }

            RowLayout {
                Layout.fillWidth: true
                Label { text: qsTr("Past: ") + (root.timelineFacade ? root.timelineFacade.onionPastFrames : 2); color: root.colorTextSecondary; font.pixelSize: 12; Layout.fillWidth: true }
                PillButton { flat: true; compact: true; text: "−"; onClicked: if (root.timelineFacade) root.timelineFacade.onionPastFrames = Math.max(0, Math.min(6, root.timelineFacade.onionPastFrames - 1)) }
                PillButton { flat: true; compact: true; text: "+"; onClicked: if (root.timelineFacade) root.timelineFacade.onionPastFrames = Math.max(0, Math.min(6, root.timelineFacade.onionPastFrames + 1)) }
            }

            RowLayout {
                Layout.fillWidth: true
                Label { text: qsTr("Future: ") + (root.timelineFacade ? root.timelineFacade.onionFutureFrames : 1); color: root.colorTextSecondary; font.pixelSize: 12; Layout.fillWidth: true }
                PillButton { flat: true; compact: true; text: "−"; onClicked: if (root.timelineFacade) root.timelineFacade.onionFutureFrames = Math.max(0, Math.min(6, root.timelineFacade.onionFutureFrames - 1)) }
                PillButton { flat: true; compact: true; text: "+"; onClicked: if (root.timelineFacade) root.timelineFacade.onionFutureFrames = Math.max(0, Math.min(6, root.timelineFacade.onionFutureFrames + 1)) }
            }

            CapsuleSlider {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                from: 0.0
                to: 1.0
                value: root.timelineFacade ? root.timelineFacade.onionOpacity : 0.4
                onMoved: if (root.timelineFacade) root.timelineFacade.onionOpacity = value
            }
        }
    }
}
