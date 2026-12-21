/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Collapsible touch-first Filmstrip Timeline dock for v2.0.0 Animation Mode.
 * Figma 06_Animation_Timeline / AnimationTimelineBar (4:283): 1148x129 glass
 * popover bar (radius 16, popover shadow). Transport row at 15dp inset with
 * "Play 24 FPS" pill + "Frame 04 / 24" readout on the left, Onion Skin toggle
 * + "Keyframe" add button on the right; filmstrip of 84x64 frames at pitch 92
 * with top frame number and 8dp keyframe dot. Preserves all timeline facade
 * bindings (transport, loop, FPS, frame ops, onion popover, export, collapse).
 */
Item {
    id: root

    property var timelineFacade: null
    property var legacyDialogBridge: null
    property real uiScale: 1.0
    readonly property bool isCompact: width < 600
    readonly property bool isCollapsed: timelineFacade ? timelineFacade.collapsed : false
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property int visualPill: 27

    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)
    readonly property color accentTintHold: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.4)

    height: Math.max(isCollapsed ? 52 : 120, Math.round((isCollapsed ? 58 : (isCompact ? 136 : 129)) * uiScale))

    Behavior on height { NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic } }

    GlassSurface {
        anchors.fill: parent
        cornerRadius: AnimaTokens.radiusPopover
        surfaceColor: root.colorSurfacePopover
        shadowColor: AnimaTokens.popoverShadow
        shadowRadius: AnimaTokens.popoverShadowRadius
        shadowOffsetY: AnimaTokens.popoverShadowOffsetY
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 15
        anchors.rightMargin: 15
        anchors.topMargin: 4
        anchors.bottomMargin: root.isCollapsed ? 10 : 15
        spacing: 2

        // Transport bar (Figma 4:284: 15,13 1118x27; hit boxes stay >= 44dp).
        Flickable {
            id: transportFlick
            Layout.fillWidth: true
            Layout.preferredHeight: root.minTouch
            contentWidth: transportRow.width
            contentHeight: height
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            RowLayout {
                id: transportRow
                width: Math.max(transportFlick.width, implicitWidth)
                height: root.minTouch
                spacing: 6

                // Previous frame
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Previous Frame")
                    Accessible.name: qsTr("Previous Frame")
                    onClicked: if (root.timelineFacade) root.timelineFacade.prevFrame()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: parent.parent.pressed ? AnimaTokens.controlFillStrong : "transparent"
                        }
                    }
                    contentItem: Item {
                        AnimaIcon {
                            anchors.centerIn: parent
                            iconName: "prev-frame"
                            size: AnimaTokens.iconSize
                            fallbackText: qsTr("⏮")
                            fallbackPixelSize: 14
                            color: root.colorTextPrimary
                        }
                    }
                }

                // Figma Btn/Play: 100x27 accent pill "Play 24 FPS".
                Button {
                    id: playBtn
                    implicitWidth: Math.max(100, playLbl.implicitWidth + 28)
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Play / Pause (Space)")
                    Accessible.name: qsTr("Play or Pause")
                    onClicked: if (root.timelineFacade) root.timelineFacade.togglePlay()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: playBtn.hovered ? Qt.lighter(root.colorAccent, 1.1) : root.colorAccent
                        }
                    }
                    contentItem: Item {
                        implicitWidth: playLbl.implicitWidth
                        implicitHeight: playLbl.implicitHeight
                        Text {
                            id: playLbl
                            anchors.centerIn: parent
                            text: ((root.timelineFacade && root.timelineFacade.playing) ? qsTr("Pause") : qsTr("Play"))
                                  + " " + (root.timelineFacade ? root.timelineFacade.fps : 12) + " FPS"
                            color: root.colorTextPrimary
                            font.pixelSize: 15
                            font.weight: Font.DemiBold
                        }
                    }
                }

                // Next frame
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Next Frame")
                    Accessible.name: qsTr("Next Frame")
                    onClicked: if (root.timelineFacade) root.timelineFacade.nextFrame()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: parent.parent.pressed ? AnimaTokens.controlFillStrong : "transparent"
                        }
                    }
                    contentItem: Item {
                        AnimaIcon {
                            anchors.centerIn: parent
                            iconName: "next-frame"
                            size: AnimaTokens.iconSize
                            fallbackText: qsTr("⏭")
                            fallbackPixelSize: 14
                            color: root.colorTextPrimary
                        }
                    }
                }

                // Figma "Frame 04 / 24" readout.
                Label {
                    id: frameReadout
                    text: {
                        if (!root.timelineFacade) return qsTr("Frame 01 / 01")
                        var total = root.timelineFacade.totalFrames > 0
                                ? root.timelineFacade.totalFrames
                                : root.timelineFacade.frames.length
                        function pad(n) { return n < 10 ? "0" + n : String(n) }
                        return qsTr("Frame %1 / %2").arg(pad(root.timelineFacade.currentFrame + 1)).arg(pad(Math.max(1, total)))
                    }
                    color: root.colorTextSecondary
                    font.pixelSize: 15
                    Layout.leftMargin: 4
                    Layout.rightMargin: 4
                }

                // Loop playback toggle
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Loop Playback")
                    Accessible.name: qsTr("Loop Playback")
                    readonly property bool loopOn: Boolean(root.timelineFacade && root.timelineFacade.looping)
                    onClicked: if (root.timelineFacade) root.timelineFacade.looping = !root.timelineFacade.looping
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: parent.parent.loopOn ? root.accentTint
                                 : parent.parent.pressed ? AnimaTokens.controlFillStrong
                                 : "transparent"
                        }
                    }
                    contentItem: Text {
                        text: qsTr("↻")
                        color: parent.loopOn ? root.colorAccent : root.colorTextPrimary
                        font.pixelSize: 15
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                // FPS cycle
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Cycle FPS")
                    Accessible.name: qsTr("Cycle FPS")
                    onClicked: if (root.timelineFacade) root.timelineFacade.cycleFps()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: root.colorSurfaceCard
                            border.width: 1
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Text {
                        text: qsTr("FPS")
                        color: root.colorTextPrimary
                        font.pixelSize: 11
                        font.weight: Font.Medium
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                Item { Layout.fillWidth: true; Layout.minimumWidth: 8 }

                // Figma Onion Skin Toggle: label + 42x24 ToggleSwitch.
                Button {
                    implicitHeight: root.minTouch
                    implicitWidth: Math.max(root.minTouch, onionLbl.implicitWidth + 12)
                    Accessible.name: qsTr("Onion Skin Settings")
                    onClicked: if (root.timelineFacade) root.timelineFacade.toggleOnionSkinPopover()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: (root.timelineFacade && root.timelineFacade.onionSkinOpen) ? root.accentTint
                                 : parent.parent.pressed ? AnimaTokens.controlFillStrong
                                 : "transparent"
                        }
                    }
                    contentItem: Item {
                        implicitWidth: onionLbl.implicitWidth
                        implicitHeight: onionLbl.implicitHeight
                        Text {
                            id: onionLbl
                            anchors.centerIn: parent
                            text: qsTr("Onion Skin")
                            color: (root.timelineFacade && root.timelineFacade.onionSkinOpen)
                                   ? root.colorAccent : root.colorTextSecondary
                            font.pixelSize: 15
                            font.weight: Font.Medium
                        }
                    }
                }

                IosSwitch {
                    Layout.preferredWidth: 42
                    Layout.preferredHeight: root.minTouch
                    implicitWidth: 42
                    implicitHeight: root.minTouch
                    padding: 0
                    spacing: 0
                    checked: root.timelineFacade ? root.timelineFacade.onionSkinEnabled : true
                    onToggled: if (root.timelineFacade) root.timelineFacade.onionSkinEnabled = checked
                }

                // Figma Btn/Add Keyframe: 96x25 pill with plus icon + "Keyframe".
                Button {
                    id: keyBtn
                    implicitWidth: Math.max(96, keyLbl.implicitWidth + 40)
                    implicitHeight: root.minTouch
                    Accessible.name: qsTr("Add Keyframe")
                    onClicked: if (root.timelineFacade) root.timelineFacade.addBlankFrame()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: keyBtn.pressed ? AnimaTokens.controlFillStrong : AnimaTokens.controlFill
                            border.width: 1
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        implicitWidth: keyRow.implicitWidth
                        implicitHeight: keyRow.implicitHeight
                        Row {
                            id: keyRow
                            anchors.centerIn: parent
                            spacing: 6
                            AnimaIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                iconName: "plus"
                                size: 13
                                fallbackText: qsTr("+")
                                fallbackPixelSize: 13
                                color: root.colorTextPrimary
                            }
                            Text {
                                id: keyLbl
                                anchors.verticalCenter: parent.verticalCenter
                                text: qsTr("Keyframe")
                                color: root.colorTextPrimary
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                        }
                    }
                }

                // Duplicate current frame
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Duplicate Frame")
                    Accessible.name: qsTr("Duplicate Frame")
                    onClicked: if (root.timelineFacade) root.timelineFacade.duplicateCurrentFrame()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: root.colorSurfaceCard
                            border.width: 1
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        AnimaIcon {
                            anchors.centerIn: parent
                            iconName: "duplicate"
                            size: 18
                            fallbackText: qsTr("⧉")
                            fallbackPixelSize: 13
                            color: root.colorTextPrimary
                        }
                    }
                }

                // Delete current frame (Batch 15: disabled at a single frame).
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    enabled: root.timelineFacade ? root.timelineFacade.frames.length > 1 : false
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Delete Frame")
                    Accessible.name: qsTr("Delete current frame")
                    onClicked: if (root.timelineFacade) root.timelineFacade.deleteCurrentFrame()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: root.colorSurfaceCard
                            border.width: 1
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        AnimaIcon {
                            anchors.centerIn: parent
                            iconName: "trash"
                            size: 18
                            fallbackText: qsTr("⌫")
                            fallbackPixelSize: 12
                            color: parent.enabled ? root.colorTextPrimary : root.colorTextSecondary
                        }
                    }
                }

                // Export animation renderer
                Button {
                    id: exportBtn
                    implicitWidth: Math.max(root.minTouch, exportLbl.implicitWidth + 24)
                    implicitHeight: root.minTouch
                    Accessible.name: qsTr("Export animation")
                    onClicked: if (root.legacyDialogBridge) root.legacyDialogBridge.openAnimationRenderer()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: exportBtn.pressed ? AnimaTokens.controlFillStrong : AnimaTokens.controlFill
                            border.width: 1
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        implicitWidth: exportLbl.implicitWidth
                        implicitHeight: exportLbl.implicitHeight
                        Text {
                            id: exportLbl
                            anchors.centerIn: parent
                            text: qsTr("Export")
                            color: root.colorTextPrimary
                            font.pixelSize: 12
                            font.weight: Font.Medium
                        }
                    }
                }

                // Collapse / expand
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    ToolTip.visible: hovered
                    ToolTip.delay: 400
                    ToolTip.text: qsTr("Collapse Timeline")
                    Accessible.name: qsTr("Collapse Timeline")
                    onClicked: if (root.timelineFacade) root.timelineFacade.collapsed = !root.timelineFacade.collapsed
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: root.visualPill
                            radius: AnimaTokens.radiusPill
                            color: parent.parent.pressed ? AnimaTokens.controlFillStrong : "transparent"
                        }
                    }
                    contentItem: Text {
                        text: root.isCollapsed ? qsTr("▴") : qsTr("▾")
                        color: root.colorTextSecondary
                        font.pixelSize: 15
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }
        }

        // Figma Keyframe Filmstrip (4:298): 84x64 frames at pitch 92 (8dp gap),
        // frame number top-center and 8dp keyframe dot at bottom-center.
        ListView {
            id: filmstrip
            visible: !root.isCollapsed
            Layout.fillWidth: true
            Layout.fillHeight: true
            orientation: ListView.Horizontal
            clip: true
            spacing: 8
            model: root.timelineFacade ? root.timelineFacade.frames : []

            delegate: Rectangle {
                readonly property bool isCurrent: Boolean(root.timelineFacade && root.timelineFacade.currentFrame === modelData.index)
                width: Math.max(72, Math.round(84 * root.uiScale))
                height: ListView.view.height
                radius: AnimaTokens.radiusCard
                color: isCurrent ? root.accentTint : root.colorSurfaceCard
                border.width: isCurrent ? 2 : 1
                border.color: isCurrent ? root.colorAccent : root.colorHairline

                // Frame number (Figma 4:300: top-center, 12dp tall).
                Label {
                    anchors.top: parent.top
                    anchors.topMargin: 7
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: {
                        var raw = String(modelData.label)
                        return raw.length < 2 ? "0" + raw : raw
                    }
                    color: modelData.isKey ? root.colorTextPrimary : root.colorTextSecondary
                    font.pixelSize: 12
                    font.weight: modelData.isKey ? Font.DemiBold : Font.Medium
                }

                // Keyframe dot (Figma 4:301: 8x8 ellipse bottom-center).
                Rectangle {
                    visible: modelData.isKey === true
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 7
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 8
                    height: 8
                    radius: 4
                    color: root.colorAccent
                }

                // Hold-frame stretch indicator (holdSpan > 1).
                Rectangle {
                    visible: modelData.holdSpan > 1
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    anchors.bottomMargin: 2
                    height: 3
                    radius: 1.5
                    color: root.accentTintHold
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
        height: 300
        x: Math.max(8, Math.min(root.width - width - 8, root.width * 0.5 - width * 0.5))
        y: -height - 8
        padding: 15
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

        background: GlassSurface {
            cornerRadius: AnimaTokens.radiusPopover
            surfaceColor: AnimaTokens.popoverBg
            shadowColor: AnimaTokens.popoverShadow
            shadowRadius: AnimaTokens.popoverShadowRadius
            shadowOffsetY: AnimaTokens.popoverShadowOffsetY
        }

        ColumnLayout {
            anchors.fill: parent
            spacing: 10

            IosSwitch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                font.pixelSize: 13
                text: qsTr("Onion Skin")
                checked: root.timelineFacade ? root.timelineFacade.onionSkinEnabled : true
                onToggled: if (root.timelineFacade) root.timelineFacade.onionSkinEnabled = checked
            }

            IosSwitch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                font.pixelSize: 13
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
