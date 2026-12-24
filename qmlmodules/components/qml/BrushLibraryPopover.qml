/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Transient Brush Library & Studio popover for Phase 4.
 * Figma 02_Tablet / BrushLibraryPopover (node 1:366): 380x317 glass popover,
 * 15dp inset, header (15dp SemiBold title + pin), PillTab category strip
 * (27dp visual, 44dp hit), two-column 168x72 BrushCard grid. The Brush Studio
 * view reuses the same chrome with a tab rail + parameter sliders.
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

    // Apple-style 4/8pt popover rhythm: 16dp outer padding, 12dp between
    // major sections, 8dp grid gutters / card padding.
    readonly property int popoverPadding: AnimaTokens.spaceLg
    readonly property int sectionSpacing: AnimaTokens.spaceMd
    readonly property int gridGutter: AnimaTokens.spaceSm
    readonly property int brushCardHeight: 72
    // GridView.count works for both ListModel mocks and QAbstractListModel
    // facades exposed from C++; fall back to a single row when empty.
    readonly property int libraryRows: Math.max(1, Math.ceil(Math.max(0, brushGrid.count) / 2))
    readonly property int libraryGridHeight: Math.max(root.brushCardHeight,
        root.libraryRows * (root.brushCardHeight + root.gridGutter) - root.gridGutter)
    readonly property int popoverTopGap: AnimaTokens.spaceLg + AnimaTokens.topBarHeight + AnimaTokens.spaceMd
    readonly property int maxPopoverHeight: root.isCompact
        ? Math.min(480, parent ? parent.height * 0.7 : 440)
        : 480

    readonly property bool studioOpen: Boolean(brushModel && brushModel.studioOpen)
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
    // 380px popover anchored to the top-right viewport safe margin; height
    // hugs the library rows and caps at maxPopoverHeight so there is no dead
    // vertical whitespace under the last row.
    width: isCompact ? (parent ? parent.width : 380) : 380
    height: Math.min(root.maxPopoverHeight,
                     root.studioOpen ? 420 : (contentColumn.implicitHeight + root.popoverPadding * 2))
    x: isCompact ? 0 : (parent ? parent.width - width - AnimaTokens.spaceLg : 0)
    y: isCompact ? (parent ? parent.height - height : 0) : root.popoverTopGap
    padding: root.popoverPadding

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
        id: contentColumn
        anchors.fill: parent
        spacing: root.sectionSpacing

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

        // Figma "Popover Header": 18dp visual row, title left, 18dp action
        // icons right (pin + close keep 44dp hit boxes centered on the row).
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 18

            Label {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: root.studioOpen ? qsTr("Brush Studio") : qsTr("Brush Library")
                color: root.colorTextPrimary
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

            RowLayout {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0

                PillButton {
                    visible: root.studioOpen
                    flat: true
                    compact: true
                    text: qsTr("Library")
                    leftPadding: 14
                    rightPadding: 14
                    Accessible.name: qsTr("Back to Brush Library")
                    onClicked: {
                        if (root.brushModel) {
                            root.brushModel.studioOpen = false
                        }
                    }
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: 27
                            radius: AnimaTokens.radiusPill
                            color: parent.parent.pressed ? AnimaTokens.controlFillStrong : AnimaTokens.controlFill
                            border.width: 1
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        implicitWidth: libLabel.implicitWidth
                        implicitHeight: libLabel.implicitHeight
                        Text {
                            id: libLabel
                            anchors.centerIn: parent
                            text: qsTr("Library")
                            color: root.colorTextPrimary
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }
                    }
                }

                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    Accessible.name: root.pinned ? qsTr("Unpin Brush Popover") : qsTr("Pin Brush Popover")
                    onClicked: root.pinned = !root.pinned
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: 36
                            height: 36
                            radius: AnimaTokens.radiusButton
                            color: parent.parent.pressed ? AnimaTokens.controlFillStrong
                                 : parent.parent.hovered ? AnimaTokens.controlFill : "transparent"
                        }
                    }
                    contentItem: Item {
                        AnimaIcon {
                            anchors.centerIn: parent
                            iconName: "pin"
                            size: 18
                            fallbackText: qsTr("⊙")
                            color: root.pinned ? root.colorAccent : root.colorTextPrimary
                        }
                    }
                }

                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    hoverEnabled: true
                    Accessible.name: qsTr("Close Brush Popover")
                    onClicked: root.close()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: 36
                            height: 36
                            radius: AnimaTokens.radiusButton
                            color: parent.parent.pressed ? AnimaTokens.controlFillStrong
                                 : parent.parent.hovered ? AnimaTokens.controlFill : "transparent"
                        }
                    }
                    contentItem: Item {
                        AnimaIcon {
                            anchors.centerIn: parent
                            iconName: "close"
                            size: 18
                            fallbackText: qsTr("×")
                            color: root.colorTextPrimary
                        }
                    }
                }
            }
        }

        // Figma "Tabs": PillTab strip (27dp visual pill, 44dp hit target).
        // Compact 8dp pill padding + 4dp gap keeps all six categories inside
        // the 348dp content well; Flickable still handles any overflow cleanly
        // with a soft right-edge fade instead of a hard mid-word chop.
        Item {
            visible: !root.studioOpen
            Layout.fillWidth: true
            Layout.preferredHeight: 27

            Flickable {
                id: catFlick
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: root.minTouch
                contentWidth: catRow.implicitWidth
                contentHeight: height
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Row {
                    id: catRow
                    height: parent.height
                    spacing: AnimaTokens.spaceXs

                    Repeater {
                    model: root.brushModel ? root.brushModel.categories : []
                    delegate: PillButton {
                        id: catTab
                        flat: true
                        compact: true
                        text: modelData
                        leftPadding: AnimaTokens.spaceSm
                        rightPadding: AnimaTokens.spaceSm
                        active: root.brushModel && root.brushModel.activeCategory === modelData
                        Accessible.name: qsTr("Brush category %1").arg(modelData)
                        onClicked: {
                            if (root.brushModel) {
                                root.brushModel.activeCategory = modelData
                            }
                        }
                        background: Item {
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width
                                height: 27
                                radius: AnimaTokens.radiusPill
                                color: catTab.active ? root.colorAccent
                                     : catTab.pressed ? AnimaTokens.controlFillStrong
                                     : AnimaTokens.controlFill
                                border.width: catTab.active ? 0 : 1
                                border.color: root.colorHairline
                            }
                        }
                        contentItem: Item {
                            implicitWidth: catText.implicitWidth
                            implicitHeight: catText.implicitHeight
                            Text {
                                id: catText
                                anchors.centerIn: parent
                                text: catTab.text
                                color: catTab.active ? AnimaTokens.textPrimary : root.colorTextSecondary
                                font.pixelSize: 13
                                font.weight: catTab.active ? Font.DemiBold : Font.Medium
                            }
                        }
                    }
                    }
                }
            }

            // Soft right-edge affordance only when the strip must scroll.
            Rectangle {
                visible: catFlick.contentWidth > catFlick.width
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                width: AnimaTokens.spaceLg
                height: parent.height
                enabled: false
                color: "transparent"
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "transparent" }
                    GradientStop { position: 1.0; color: root.colorSurfacePopover }
                }
            }
        }

        // Figma "Brush Grid": two columns of 72dp-tall BrushCards with 8dp
        // gutters (spaceSm); height is content-driven and capped by the popup.
        // Each cell is half the content well and centers a gutter-inset card,
        // so two columns always fit without wrapping (2 * cellWidth <= width).
        GridView {
            id: brushGrid
            visible: !root.studioOpen
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.preferredHeight: root.libraryGridHeight
            Layout.minimumHeight: root.brushCardHeight
            clip: true
            cellWidth: Math.max(1, Math.floor(width / 2))
            cellHeight: root.brushCardHeight + root.gridGutter
            model: root.brushModel

            delegate: Item {
                id: brushCard
                readonly property bool isSelected: root.brushModel && root.brushModel.activePresetId === model.presetId
                width: brushGrid.cellWidth
                height: brushGrid.cellHeight

                Rectangle {
                    id: card
                    width: brushGrid.cellWidth - root.gridGutter
                    height: root.brushCardHeight
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: parent.top
                    radius: AnimaTokens.radiusCard
                    color: brushCard.isSelected ? AnimaTokens.accentBlue : root.colorSurfaceCard
                    border.width: 1
                    border.color: brushCard.isSelected ? root.colorAccent : root.colorHairline

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (root.brushModel) {
                                root.brushModel.selectPreset(model.presetId)
                            }
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.margins: AnimaTokens.spaceSm
                        spacing: AnimaTokens.spaceXs

                        Rectangle {
                            Layout.preferredWidth: 44
                            Layout.preferredHeight: 42
                            Layout.alignment: Qt.AlignVCenter
                            radius: 6
                            color: AnimaTokens.canvasWell
                            border.width: 1
                            border.color: root.colorHairline
                            clip: true

                            Image {
                                anchors.fill: parent
                                source: model.strokePreviewUrl
                                fillMode: Image.PreserveAspectFit
                                asynchronous: true
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            Layout.minimumWidth: 0
                            Layout.alignment: Qt.AlignVCenter
                            // Non-breaking hyphen keeps names like "G-Pen"
                            // together instead of wrapping as "G-" / "Pen".
                            text: model.name.replace(/-/g, "\u2011")
                            color: root.colorTextPrimary
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                            maximumLineCount: 2
                            wrapMode: Text.WordWrap
                        }

                        PillButton {
                            flat: true
                            iconName: "brush-library"
                            iconSize: 18
                            fallbackText: qsTr("✎")
                            implicitWidth: root.minTouch
                            implicitHeight: root.minTouch
                            // Keep the full 44dp hit target while trimming
                            // the horizontal layout footprint so the label
                            // gets enough room beside the 44dp preview.
                            Layout.leftMargin: -10
                            Layout.rightMargin: -10
                            Layout.alignment: Qt.AlignVCenter
                            Accessible.name: qsTr("Open Brush Studio")
                            onClicked: {
                                if (root.brushModel) {
                                    root.brushModel.openStudioForPreset(model.presetId)
                                }
                            }
                            background: Item {
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 32
                                    height: 32
                                    radius: AnimaTokens.radiusButton
                                    color: parent.parent.pressed ? root.accentTintStrong
                                         : parent.parent.hovered ? AnimaTokens.controlFill
                                         : "transparent"
                                }
                            }
                            contentItem: Item {
                                AnimaIcon {
                                    anchors.centerIn: parent
                                    iconName: "brush-library"
                                    size: 18
                                    fallbackText: qsTr("✎")
                                    color: root.colorTextPrimary
                                }
                            }
                        }
                    }
                }
            }
        }

        // Compact tabbed Brush Studio drawer (engine-aware)
        RowLayout {
            visible: root.studioOpen
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: root.sectionSpacing

            ListView {
                Layout.preferredWidth: root.isCompact ? 116 : 148
                Layout.fillHeight: true
                clip: true
                spacing: AnimaTokens.spaceXs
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
                spacing: root.gridGutter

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
                        spacing: root.gridGutter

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
                                    radius: AnimaTokens.radiusButton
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
                    }
                }
            }
        }
    }
}
