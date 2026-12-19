/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Two-column transient Brush Library & Studio popover for Phase 4.
 * Designed to reuse existing lager:: paintop models via KisBrushLibraryModel.
 * Tokens mirror krita-anima-figma/tokens/kis-theme-tokens.json.
 */
PopoverCard {
    id: root

    property var brushModel: null
    property real uiScale: 1.0
    property bool pinned: false
    readonly property bool isCompact: parent ? parent.width < 600 : false
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    property string activeStudioTab: "Stroke Path"

    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    //! Accent-derived selection/press tints, computed from AnimaTokens.accentBlue
    //! so no literal hex is introduced. The raw translucent-accent values are
    //! shared with out-of-scope files, so they cannot be minted as canonical
    //! tokens without failing check-ui-parity.py repo-wide.
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)
    readonly property color accentTintStrong: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.27)

    visible: brushModel ? brushModel.popoverOpen : false
    modal: false
    focus: !pinned
    closePolicy: pinned ? Popup.CloseOnEscape : (Popup.CloseOnEscape | Popup.CloseOnPressOutside)
    width: isCompact ? (parent ? parent.width : 360) : 520
    height: isCompact ? Math.min(480, parent ? parent.height * 0.7 : 440) : 520
    x: isCompact ? 0 : (parent ? parent.width - width - 16 : 0)
    y: isCompact ? (parent ? parent.height - height : 0) : 64
    padding: 12

    onClosed: {
        if (root.brushModel && root.brushModel.popoverOpen) {
            root.brushModel.dismissOnCanvasTouch()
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


    ColumnLayout {
        anchors.fill: parent
        spacing: 10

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
                text: (root.brushModel && root.brushModel.studioOpen) ? qsTr("Brush Studio") : qsTr("Brush Library")
                color: root.colorTextPrimary
                font.pixelSize: 16
                font.weight: Font.DemiBold
                Layout.fillWidth: true
            }

            PillButton {

                flat: true
                visible: root.brushModel ? root.brushModel.studioOpen : false
                text: qsTr("Library")
                implicitHeight: root.minTouch
                onClicked: {
                    if (root.brushModel) {
                        root.brushModel.studioOpen = false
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
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: 12
                    rightPadding: 12
                }
            }

            PillButton {

                flat: true
                text: qsTr("×")
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                Accessible.name: qsTr("Close Brush Popover")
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

        // Two-column Library view
        RowLayout {
            visible: !(root.brushModel && root.brushModel.studioOpen)
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            ListView {
                Layout.preferredWidth: root.isCompact ? 112 : 148
                Layout.fillHeight: true
                clip: true
                spacing: 4
                model: root.brushModel ? root.brushModel.categories : []

                delegate: Button {
                    width: ListView.view.width
                    height: root.minTouch
                    readonly property bool isSelected: root.brushModel && root.brushModel.activeCategory === modelData
                    onClicked: {
                        if (root.brushModel) {
                            root.brushModel.activeCategory = modelData
                        }
                    }
                    background: Rectangle {
                        radius: 10
                        color: parent.isSelected ? root.accentTint : "transparent"
                    }
                    contentItem: Label {
                        text: modelData
                        color: parent.isSelected ? root.colorTextPrimary : root.colorTextSecondary
                        font.pixelSize: 13
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 10
                    }
                }
            }

            ListView {
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                spacing: 8
                model: root.brushModel

                delegate: Rectangle {
                    readonly property bool isSelected: root.brushModel && root.brushModel.activePresetId === model.presetId
                    width: ListView.view.width
                    height: 72
                    radius: AnimaTokens.radiusCard
                    color: isSelected ? AnimaTokens.accentBlue : root.colorSurfaceCard
                    border.width: 1
                    border.color: isSelected ? root.colorAccent : root.colorHairline

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: 8
                        spacing: 8

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            MouseArea {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                onClicked: {
                                    if (root.brushModel) {
                                        root.brushModel.selectPreset(model.presetId)
                                    }
                                }

                                ColumnLayout {
                                    anchors.fill: parent
                                    spacing: 2

                                    Label {
                                        text: model.name
                                        color: root.colorTextPrimary
                                        font.pixelSize: 12
                                        font.weight: Font.DemiBold
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 24
                                        radius: 6
                                        color: AnimaTokens.canvasWell
                                        clip: true

                                        Image {
                                            anchors.fill: parent
                                            source: model.strokePreviewUrl
                                            fillMode: Image.PreserveAspectFit
                                            asynchronous: true
                                        }
                                    }
                                }
                            }
                        }

                        PillButton {

                            flat: true
                            text: qsTr("Edit")
                            implicitWidth: 52
                            implicitHeight: root.minTouch
                            Accessible.name: qsTr("Open Brush Studio")
                            onClicked: {
                                if (root.brushModel) {
                                    root.brushModel.openStudioForPreset(model.presetId)
                                }
                            }
                            background: Rectangle {
                                radius: 10
                                color: parent.pressed ? root.accentTintStrong : AnimaTokens.borderHairline
                            }
                            contentItem: Label {
                                text: parent.text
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

        // Compact tabbed Brush Studio drawer (engine-aware)
        RowLayout {
            visible: root.brushModel ? root.brushModel.studioOpen : false
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 10

            ListView {
                Layout.preferredWidth: root.isCompact ? 116 : 148
                Layout.fillHeight: true
                clip: true
                spacing: 4
                model: root.brushModel ? root.brushModel.studioTabs : []

                delegate: Button {
                    width: ListView.view.width
                    height: root.minTouch
                    readonly property bool isTabSelected: root.activeStudioTab === modelData
                    onClicked: root.activeStudioTab = modelData
                    background: Rectangle {
                        radius: 10
                        color: parent.isTabSelected ? root.accentTint : "transparent"
                    }
                    contentItem: Label {
                        text: modelData
                        color: parent.isTabSelected ? root.colorTextPrimary : root.colorTextSecondary
                        font.pixelSize: 13
                        elide: Text.ElideRight
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 10
                    }
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 6

                Label {
                    text: root.activeStudioTab + (root.brushModel && root.brushModel.activeEngineId ? " · " + root.brushModel.activeEngineId : "")
                    color: root.colorTextPrimary
                    font.pixelSize: 14
                    font.weight: Font.Medium
                }

                Flickable {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    contentHeight: fineCol.implicitHeight
                    boundsBehavior: Flickable.StopAtBounds
                    clip: true

                    ColumnLayout {
                        id: fineCol
                        width: parent.width
                        spacing: 10

                        // Tip shape chips.
                        Repeater {
                            model: (root.brushModel ? root.brushModel.tipShapes : ["Round", "Flat", "Chalk", "Rake"])
                                       .map(function (name) { return { tab: root.activeStudioTab, name: name } })

                            delegate: PillButton {
                                id: tipChip
                                required property int index
                                required property var modelData
                                flat: true
                                Layout.fillWidth: true
                                implicitHeight: root.minTouch
                                readonly property bool selected: root.brushModel
                                        ? Math.round(root.brushModel.studioParameter(root.activeStudioTab, "tip")) === index
                                        : index === 0
                                text: modelData.name
                                Accessible.name: qsTr("Brush tip shape %1").arg(modelData.name)
                                onClicked: {
                                    if (root.brushModel) {
                                        root.brushModel.setStudioParameter(root.activeStudioTab, "tip", index)
                                    }
                                }
                                background: Rectangle {
                                    radius: 10
                                    color: tipChip.selected ? root.accentTintStrong : (tipChip.pressed ? root.accentTint : root.colorSurfaceCard)
                                    border.width: 1
                                    border.color: tipChip.selected ? root.colorAccent : root.colorHairline
                                }
                                contentItem: Label {
                                    text: tipChip.text
                                    color: tipChip.selected ? root.colorAccent : root.colorTextPrimary
                                    font.pixelSize: 12
                                    font.weight: tipChip.selected ? Font.DemiBold : Font.Normal
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }

                        Repeater {
                            model: [
                                { tab: root.activeStudioTab, key: "flow",       label: qsTr("Flow"),            min: 0.0,  max: 1.0, pct: true  },
                                { tab: root.activeStudioTab, key: "spacing",    label: qsTr("Spacing"),         min: 0.01, max: 2.0, pct: false },
                                { tab: root.activeStudioTab, key: "stabilizer", label: qsTr("Stabilization"),   min: 0.0,  max: 1.0, pct: true  },
                                { tab: root.activeStudioTab, key: "grain",      label: qsTr("Grain / Texture"), min: 0.0,  max: 1.0, pct: true  }
                            ]

                            delegate: ColumnLayout {
                                id: paramCol
                                required property var modelData
                                required property int index
                                Layout.fillWidth: true
                                spacing: 2

                                readonly property real shown: root.brushModel
                                        ? root.brushModel.studioParameter(root.activeStudioTab, modelData.key)
                                        : modelData.min

                                Label {
                                    Layout.fillWidth: true
                                    text: modelData.label + "  ·  "
                                          + (modelData.pct ? Math.round(paramCol.shown * 100) + "%"
                                                           : paramCol.shown.toFixed(2))
                                    color: root.colorTextSecondary
                                    font.pixelSize: 12
                                }

                                CapsuleSlider {
                                    Layout.fillWidth: true
                                    implicitHeight: root.minTouch
                                    from: modelData.min
                                    to: modelData.max
                                    value: root.brushModel ? root.brushModel.studioParameter(root.activeStudioTab, modelData.key) : modelData.min
                                    Accessible.name: modelData.label
                                    onMoved: {
                                        if (root.brushModel) {
                                            root.brushModel.setStudioParameter(root.activeStudioTab, modelData.key, value)
                                        }
                                    }
                                }
                            }
                        }

                        Item { Layout.preferredHeight: 4 }
                    }
                }
            }
        }
    }
}
