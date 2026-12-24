/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Responsive dark-mode QML Gallery / Welcome Screen for Phase 2 MVP.
 * Replaces KisWelcomePageWidget behind a toggle inside KisQQuickWidget.
 * Figma 04_Gallery:
 *   - 4:2 Gallery_Tablet_1180x820: brand header + Search / Settings /
 *     New Canvas, Sort & Filter PillTabs, 4-column artwork grid.
 *   - 4:67 Gallery_Phone_390x844: compact brand header + More, 2-column grid,
 *     56dp New Canvas FAB.
 *   - 4:107 NewCanvas_Sheet: 440x533 popover-glass sheet with 2-column
 *     197x62 preset cards, Advanced (Color Space & Depth) panel, HDR toggle,
 *     and Create Canvas CTA.
 * Tokens mirror krita-anima-figma/tokens/kis-theme-tokens.json.
 */
Item {
    id: root

    property var galleryModel: null
    property var cloudSyncProvider: null
    property string newCanvasColorSpace: "sRGB"
    property string newCanvasBitDepth: "8-bit"
    property string selectedPresetId: ""
    property string activeFilter: "all"
    property string searchQuery: ""
    property bool advancedOpen: true
    property bool hdrBufferEnabled: false

    readonly property bool isCompact: width < 600
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property real uiScale: 1.0
    readonly property int gridGap: root.isCompact ? 12 : 20
    readonly property int gridColumns: root.isCompact
            ? 2
            : Math.max(3, Math.floor((width - 48 + gridGap) / 288))

    readonly property var colorSpaceOptions: root.galleryModel
            ? root.galleryModel.colorSpaceOptions
            : ["sRGB", "Display P3", "Adobe RGB", "CMYK", "Grayscale"]
    readonly property var bitDepthOptions: root.galleryModel
            ? root.galleryModel.bitDepthOptions
            : ["8-bit", "16-bit", "32-bit float"]
    readonly property var filterTabs: [
        { id: "all",      label: qsTr("All Artwork") },
        { id: "recent",   label: qsTr("Recent") },
        { id: "progress", label: qsTr("In Progress") },
        { id: "stacks",   label: qsTr("Stacks") }
    ]

    readonly property color colorBg: AnimaTokens.surfaceCanvas
    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorBorderSubtle: AnimaTokens.borderSubtle
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)
    readonly property color accentTintStrong: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.30)

    function presetAt(index) {
        var presets = root.galleryModel ? root.galleryModel.canvasPresets : []
        if (!presets || index < 0 || index >= presets.length) return null
        return presets[index]
    }

    function selectedPreset() {
        var presets = root.galleryModel ? root.galleryModel.canvasPresets : []
        if (!presets || presets.length === 0) return null
        for (var i = 0; i < presets.length; ++i) {
            if (presets[i].id === root.selectedPresetId) return presets[i]
        }
        return presets[0]
    }

    function createSelectedCanvas() {
        var preset = root.selectedPreset()
        if (root.galleryModel && preset) {
            root.galleryModel.createCanvasFromPreset(
                preset.id,
                preset.width,
                preset.height,
                preset.dpi,
                root.newCanvasColorSpace,
                root.newCanvasBitDepth
            )
        }
        presetPopup.close()
    }

    Rectangle {
        anchors.fill: parent
        color: root.colorBg
    }

    // -----------------------------------------------------------------------
    // Main layout (reflows between tablet/desktop and compact phone layouts)
    // -----------------------------------------------------------------------
    Column {
        id: mainColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: root.isCompact ? 20 : 24
        anchors.rightMargin: root.isCompact ? 20 : 24
        anchors.topMargin: root.isCompact ? 54 : 20
        spacing: 0

        // ---- Header ----
        Item {
            id: header
            width: parent.width
            height: root.isCompact ? 44 : 62

            Row {
                anchors.left: parent.left
                anchors.leftMargin: root.isCompact ? 0 : 25
                anchors.verticalCenter: parent.verticalCenter
                spacing: root.isCompact ? 8 : 12

                Rectangle {
                    width: root.isCompact ? 28 : 36
                    height: root.isCompact ? 28 : 36
                    radius: root.isCompact ? AnimaTokens.radiusButton : AnimaTokens.radiusCard
                    color: root.accentTint
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        anchors.centerIn: parent
                        text: qsTr("KA")
                        color: root.colorAccent
                        font.pixelSize: root.isCompact ? 11 : 13
                        font.weight: Font.DemiBold
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Krita Anima")
                    color: root.colorTextPrimary
                    font.pixelSize: root.isCompact ? 22 : 24
                    font.weight: Font.DemiBold
                }
            }

            // Compact: More button
            Button {
                id: phoneMoreBtn
                visible: root.isCompact
                anchors.right: parent.right
                anchors.rightMargin: -12
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: 44
                implicitHeight: 44
                hoverEnabled: true
                Accessible.name: qsTr("Gallery options")
                onClicked: phoneMorePopup.opened ? phoneMorePopup.close() : phoneMorePopup.open()
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: 36
                        height: 36
                        radius: AnimaTokens.radiusButton
                        color: phoneMoreBtn.pressed ? AnimaTokens.controlFillStrong
                             : phoneMoreBtn.hovered ? AnimaTokens.controlFill
                             : "transparent"
                    }
                }
                contentItem: Item {
                    AnimaIcon {
                        anchors.centerIn: parent
                        iconName: "actions"
                        size: 20
                        fallbackText: qsTr("⋯")
                        fallbackPixelSize: 18
                        color: root.colorTextPrimary
                    }
                }
            }

            // Tablet/Desktop: Search + Settings + New Canvas
            Row {
                visible: !root.isCompact
                anchors.right: parent.right
                anchors.rightMargin: 25
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                // Search artwork & stacks… (Figma 220x36, 44dp hit floor)
                Item {
                    width: 220
                    height: 44
                    anchors.verticalCenter: parent.verticalCenter

                    Rectangle {
                        anchors.centerIn: parent
                        width: 220
                        height: 36
                        radius: AnimaTokens.radiusPill
                        color: phoneSearchField.activeFocus ? AnimaTokens.controlFillStrong : AnimaTokens.controlFill
                        border.width: 1
                        border.color: root.colorHairline

                        AnimaIcon {
                            anchors.left: parent.left
                            anchors.leftMargin: 13
                            anchors.verticalCenter: parent.verticalCenter
                            iconName: "search"
                            size: 16
                            fallbackText: qsTr("⌕")
                            fallbackPixelSize: 15
                            color: root.colorTextSecondary
                        }

                        TextField {
                            id: phoneSearchField
                            anchors.fill: parent
                            anchors.leftMargin: 36
                            anchors.rightMargin: 14
                            background: null
                            color: root.colorTextPrimary
                            placeholderText: qsTr("Search artwork & stacks…")
                            placeholderTextColor: root.colorTextSecondary
                            selectionColor: root.colorAccent
                            selectedTextColor: root.colorTextPrimary
                            font.pixelSize: 15
                            verticalAlignment: TextInput.AlignVCenter
                            Accessible.name: qsTr("Search artwork and stacks")
                            text: root.searchQuery
                            onTextChanged: root.searchQuery = text
                        }
                    }
                }

                // Settings (Figma Btn/Settings 36x36 with 18dp actions icon)
                Button {
                    id: settingsBtn
                    implicitWidth: 44
                    implicitHeight: 44
                    hoverEnabled: true
                    Accessible.name: qsTr("Gallery settings")
                    onClicked: phoneMorePopup.opened ? phoneMorePopup.close() : phoneMorePopup.open()
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: 36
                            height: 36
                            radius: AnimaTokens.radiusButton
                            color: settingsBtn.pressed ? AnimaTokens.controlFillStrong
                                 : settingsBtn.hovered ? AnimaTokens.controlFill
                                 : AnimaTokens.controlFill
                            border.width: 1
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        AnimaIcon {
                            anchors.centerIn: parent
                            iconName: "actions"
                            size: 18
                            fallbackText: qsTr("⚙")
                            fallbackPixelSize: 15
                            color: root.colorTextPrimary
                        }
                    }
                }

                // New Canvas (Figma Btn/New Canvas 126x31 accent pill)
                Button {
                    id: newCanvasButton
                    implicitWidth: 126
                    implicitHeight: 44
                    hoverEnabled: true
                    Accessible.name: qsTr("New Canvas")
                    onClicked: {
                        if (root.selectedPresetId.length === 0) {
                            var firstPreset = root.presetAt(0)
                            if (firstPreset) root.selectedPresetId = firstPreset.id
                        }
                        presetPopup.open()
                    }
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: 126
                            height: 31
                            radius: AnimaTokens.radiusPill
                            color: newCanvasButton.pressed ? Qt.darker(root.colorAccent, 1.15) : root.colorAccent
                        }
                    }
                    contentItem: Item {
                        Row {
                            anchors.centerIn: parent
                            spacing: 8
                            AnimaIcon {
                                anchors.verticalCenter: parent.verticalCenter
                                iconName: "plus"
                                size: 15
                                fallbackText: qsTr("+")
                                fallbackPixelSize: 16
                                color: AnimaTokens.textPrimary
                            }
                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: qsTr("New Canvas")
                                color: AnimaTokens.textPrimary
                                font.pixelSize: 15
                                font.weight: Font.DemiBold
                            }
                        }
                    }
                }
            }
        }

        // ---- Sort & Filter row (tablet/desktop only; Figma 28,102 353x27) ----
        Item {
            visible: !root.isCompact
            width: parent.width
            height: root.isCompact ? 0 : 56

            Row {
                anchors.left: parent.left
                anchors.leftMargin: 4
                anchors.bottom: parent.bottom
                height: 44
                spacing: 8

                Repeater {
                    model: root.filterTabs
                    delegate: PillButton {
                        id: filterTab
                        required property var modelData
                        readonly property bool isActive: root.activeFilter === modelData.id
                        flat: true
                        compact: true
                        implicitHeight: root.minTouch
                        implicitWidth: filterLabel.implicitWidth + 26
                        leftPadding: 0
                        rightPadding: 0
                        Accessible.name: qsTr("Filter: %1").arg(modelData.label)
                        onClicked: root.activeFilter = modelData.id
                        background: Item {
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width
                                height: 27
                                radius: AnimaTokens.radiusPill
                                color: filterTab.isActive ? AnimaTokens.accentBlue
                                     : filterTab.pressed ? AnimaTokens.controlFillStrong
                                     : AnimaTokens.controlFill
                                border.width: filterTab.isActive ? 0 : 1
                                border.color: root.colorHairline
                            }
                        }
                        contentItem: Item {
                            Text {
                                id: filterLabel
                                anchors.centerIn: parent
                                text: modelData.label
                                color: filterTab.isActive ? AnimaTokens.textPrimary : root.colorTextSecondary
                                font.pixelSize: 13
                                font.weight: filterTab.isActive ? Font.DemiBold : Font.Medium
                            }
                        }
                    }
                }
            }
        }

        // Tablet spacer: sort row bottom (138) -> grid y=152 (Figma 4:30).
        Item {
            visible: !root.isCompact
            width: parent.width
            height: root.isCompact ? 0 : 14
        }

        // ---- Artwork grid ----
        GridView {
            id: artworkGrid
            // GridView derives its column count from floor(width / cellWidth),
            // so the row must include the trailing gridGap for the last column
            // to fit; cellWidth is still derived from the visible width.
            readonly property real visibleWidth: parent ? parent.width : 0
            width: visibleWidth + root.gridGap
            height: {
                var topOffset = root.isCompact ? (54 + 44 + 20) : (20 + 62 + 56 + 14)
                return Math.max(0, root.height - topOffset)
            }
            clip: true
            model: root.galleryModel
            readonly property real cardWidth: Math.max(120, cellWidth - root.gridGap)
            cellWidth: Math.floor((visibleWidth + root.gridGap) / root.gridColumns)
            cellHeight: root.isCompact ? 176 : 226

            delegate: Item {
                width: artworkGrid.cardWidth
                height: artworkGrid.cellHeight

                Rectangle {
                    id: card
                    anchors.fill: parent
                    radius: AnimaTokens.radiusCard
                    color: root.colorSurfaceCard
                    border.width: 1
                    border.color: root.colorBorderSubtle

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            if (root.galleryModel) {
                                root.galleryModel.openDocument(model.filePath)
                            }
                        }
                    }

                    // Thumbnail
                    Rectangle {
                        id: thumb
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.leftMargin: root.isCompact ? 9 : 11
                        anchors.rightMargin: root.isCompact ? 9 : 11
                        anchors.topMargin: root.isCompact ? 9 : 11
                        height: root.isCompact ? 114 : 156
                        radius: AnimaTokens.radiusButton
                        color: AnimaTokens.glassBg
                        border.width: 1
                        border.color: root.colorBorderSubtle
                        clip: true

                        Image {
                            anchors.fill: parent
                            source: model.thumbnailUrl
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            cache: true
                        }

                        // Figma Stack Badge (46x17 @10,10 in thumb)
                        Rectangle {
                            visible: model.stackCount !== undefined && model.stackCount > 1
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.leftMargin: 10
                            anchors.topMargin: 10
                            width: Math.max(46, stackText.implicitWidth + 16)
                            height: 17
                            radius: height / 2
                            color: root.accentTintStrong
                            Text {
                                id: stackText
                                anchors.centerIn: parent
                                text: qsTr("STACK")
                                color: root.colorTextPrimary
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                        }

                        // Optional v2.0.0 cloud sync status badge (hidden by default)
                        Rectangle {
                            visible: root.cloudSyncProvider !== null && root.cloudSyncProvider !== undefined
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: 6
                            width: 12
                            height: 12
                            radius: 6
                            color: AnimaTokens.semanticSuccess
                            border.width: 1
                            border.color: AnimaTokens.scrimShadow
                        }
                    }

                    // Title (Figma 16px @ y175 tablet, 15px @ y129 phone)
                    Label {
                        id: cardTitle
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: thumb.bottom
                        anchors.leftMargin: root.isCompact ? 9 : 11
                        anchors.rightMargin: root.isCompact ? 9 : 11
                        anchors.topMargin: root.isCompact ? 6 : 8
                        text: model.title
                        color: root.colorTextPrimary
                        font.pixelSize: root.isCompact ? 15 : 16
                        font.weight: Font.Medium
                        elide: Text.ElideRight
                    }

                    // Meta (Figma 13px @ y199 tablet, 12px @ y150 phone)
                    Label {
                        anchors.left: cardTitle.left
                        anchors.right: cardTitle.right
                        anchors.top: cardTitle.bottom
                        anchors.topMargin: root.isCompact ? 2 : 4
                        text: model.resolutionLabel
                        color: root.colorTextSecondary
                        font.pixelSize: root.isCompact ? 12 : 13
                        elide: Text.ElideRight
                    }
                }
            }

            Label {
                anchors.centerIn: parent
                visible: artworkGrid.count === 0
                text: qsTr("Tap + to create a new canvas")
                color: root.colorTextSecondary
                font.pixelSize: 14
            }
        }
    }

    // ---- Compact New Canvas FAB (Figma 4:103: 56x56 @314,762) ----
    Button {
        id: newCanvasFab
        visible: root.isCompact
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.rightMargin: 20
        anchors.bottomMargin: 26
        implicitWidth: 56
        implicitHeight: 56
        hoverEnabled: true
        scale: pressed ? AnimaTokens.motionPressScale : 1.0
        Behavior on scale { SpringAnimation { spring: AnimaTokens.motionSpringStiffness; damping: AnimaTokens.motionSpringDamping; epsilon: 0.001 } }
        Accessible.name: qsTr("New Canvas")
        onClicked: {
            if (root.selectedPresetId.length === 0) {
                var firstPreset = root.presetAt(0)
                if (firstPreset) root.selectedPresetId = firstPreset.id
            }
            presetPopup.open()
        }
        background: Rectangle {
            radius: width / 2
            color: newCanvasFab.pressed ? Qt.darker(root.colorAccent, 1.15) : root.colorAccent
        }
        contentItem: Item {
            AnimaIcon {
                anchors.centerIn: parent
                iconName: "plus"
                size: 24
                fallbackText: qsTr("+")
                fallbackPixelSize: 24
                color: AnimaTokens.textPrimary
            }
        }
    }

    // -----------------------------------------------------------------------
    // New Canvas sheet (Figma 4:107: 440x533)
    // -----------------------------------------------------------------------
    Popup {
        id: presetPopup
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        width: root.isCompact ? root.width : Math.min(440, root.width - 32)
        height: root.isCompact ? Math.min(root.height - 24, 620) : Math.min(533, root.height - 32)
        x: root.isCompact ? 0 : (root.width - width) / 2
        y: root.isCompact ? root.height - height : (root.height - height) / 2
        padding: root.isCompact ? 16 : 19

        onAboutToShow: {
            if (root.selectedPresetId.length === 0) {
                var firstPreset = root.presetAt(0)
                if (firstPreset) root.selectedPresetId = firstPreset.id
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
            surfaceColor: root.colorSurfacePopover
            shadowColor: AnimaTokens.popoverShadow
            shadowRadius: AnimaTokens.popoverShadowRadius
            shadowOffsetY: AnimaTokens.popoverShadowOffsetY
        }

        // Content is split into a scrollable body and a pinned CTA footer so
        // the Create Canvas button stays visible in the 440x533 tablet sheet
        // even when presets + the expanded advanced panel (44dp hit targets)
        // exceed the available body height.
        contentItem: ColumnLayout {
            spacing: 8

            Flickable {
                id: sheetFlick
                Layout.fillWidth: true
                Layout.fillHeight: true
                contentWidth: width
                contentHeight: sheetColumn.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                ColumnLayout {
                    id: sheetColumn
                    width: sheetFlick.width
                    spacing: 0

                    // Sheet Header: 22px title + close icon (Figma 19,19 402x22)
                    Item {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 44
                        Label {
                            anchors.left: parent.left
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("New Canvas")
                            color: root.colorTextPrimary
                            font.pixelSize: 22
                            font.weight: Font.DemiBold
                        }
                        Button {
                            id: sheetCloseBtn
                            anchors.right: parent.right
                            anchors.rightMargin: -12
                            anchors.verticalCenter: parent.verticalCenter
                            implicitWidth: 44
                            implicitHeight: 44
                            hoverEnabled: true
                            Accessible.name: qsTr("Close New Canvas sheet")
                            onClicked: presetPopup.close()
                            background: Item {
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 36
                                    height: 36
                                    radius: AnimaTokens.radiusButton
                                    color: sheetCloseBtn.pressed ? AnimaTokens.controlFillStrong
                                         : sheetCloseBtn.hovered ? AnimaTokens.controlFill
                                         : "transparent"
                                }
                            }
                            contentItem: Item {
                                AnimaIcon {
                                    anchors.centerIn: parent
                                    iconName: "close"
                                    size: 20
                                    fallbackText: qsTr("✕")
                                    fallbackPixelSize: 16
                                    color: root.colorTextPrimary
                                }
                            }
                        }
                    }

                    // "Presets" label (Figma 19,55)
                    Label {
                        Layout.fillWidth: true
                        Layout.topMargin: 4
                        text: qsTr("Presets")
                        color: root.colorTextSecondary
                        font.pixelSize: 15
                        font.weight: Font.Medium
                    }

                    // Preset Grid (Figma 19,84 402x248: 197x62 cards)
                    GridLayout {
                        Layout.fillWidth: true
                        Layout.topMargin: 8
                        columns: 2
                        columnSpacing: 8
                        rowSpacing: 0

                        Repeater {
                            model: root.galleryModel ? root.galleryModel.canvasPresets : []
                            delegate: Button {
                                id: presetCard
                                required property var modelData
                                required property int index
                                readonly property bool selected: root.selectedPresetId.length > 0
                                        ? root.selectedPresetId === presetCard.modelData.id
                                        : presetCard.index === 0
                                Layout.fillWidth: true
                                Layout.preferredHeight: 62
                                hoverEnabled: true
                                Accessible.name: qsTr("Preset %1").arg(presetCard.modelData.label)
                                onClicked: root.selectedPresetId = presetCard.modelData.id
                                background: Rectangle {
                                    radius: AnimaTokens.radiusButton
                                    color: presetCard.selected ? root.accentTint
                                         : presetCard.pressed ? AnimaTokens.controlFillStrong
                                         : root.colorSurfaceCard
                                    border.width: 1
                                    border.color: presetCard.selected ? root.colorAccent : root.colorHairline
                                }
                                contentItem: ColumnLayout {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    anchors.leftMargin: 13
                                    anchors.rightMargin: 13
                                    spacing: 2

                                    Label {
                                        Layout.fillWidth: true
                                        text: presetCard.modelData.label
                                        color: root.colorTextPrimary
                                        font.pixelSize: 16
                                        font.weight: Font.Medium
                                        elide: Text.ElideRight
                                    }
                                    Label {
                                        Layout.fillWidth: true
                                        text: presetCard.modelData.width + " × " + presetCard.modelData.height
                                        color: root.colorTextSecondary
                                        font.pixelSize: 13
                                        elide: Text.ElideRight
                                    }
                                }
                            }
                        }
                    }

                    // Advanced (Color Space & Depth) panel (Figma 19,346 402x111)
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.topMargin: 12
                        Layout.preferredHeight: advColumn.implicitHeight + 20
                        radius: AnimaTokens.radiusCard
                        color: root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline

                        ColumnLayout {
                            id: advColumn
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 10
                            spacing: 2

                            // Adv Header (Figma 12,12 378x16 + chevron 16x16)
                            Item {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44

                                RowLayout {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 6

                                    Label {
                                        Layout.fillWidth: true
                                        text: qsTr("Advanced (Color Space & Depth)")
                                        color: root.colorTextPrimary
                                        font.pixelSize: 15
                                        font.weight: Font.Medium
                                        elide: Text.ElideRight
                                    }
                                    Text {
                                        text: root.advancedOpen ? qsTr("⌄") : qsTr("›")
                                        color: root.colorTextSecondary
                                        font.pixelSize: 15
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: root.advancedOpen = !root.advancedOpen
                                }
                            }

                            // Profiles: Color Space PillTabs (Figma 12,38 306x27)
                            Flickable {
                                visible: root.advancedOpen
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                contentWidth: colorRow.implicitWidth
                                contentHeight: height
                                clip: true
                                boundsBehavior: Flickable.StopAtBounds

                                Row {
                                    id: colorRow
                                    height: parent.height
                                    spacing: 6

                                    Repeater {
                                        model: root.colorSpaceOptions
                                        delegate: PillButton {
                                            id: spaceTab
                                            required property var modelData
                                            readonly property bool isActive: root.newCanvasColorSpace === spaceTab.modelData
                                            flat: true
                                            compact: true
                                            implicitHeight: root.minTouch
                                            implicitWidth: spaceTabLabel.implicitWidth + 24
                                            leftPadding: 0
                                            rightPadding: 0
                                            Accessible.name: qsTr("Color space %1").arg(spaceTab.modelData)
                                            onClicked: root.newCanvasColorSpace = spaceTab.modelData
                                            background: Item {
                                                Rectangle {
                                                    anchors.centerIn: parent
                                                    width: parent.width
                                                    height: 27
                                                    radius: AnimaTokens.radiusPill
                                                    color: spaceTab.isActive ? AnimaTokens.accentBlue
                                                         : spaceTab.pressed ? AnimaTokens.controlFillStrong
                                                         : AnimaTokens.controlFill
                                                    border.width: spaceTab.isActive ? 0 : 1
                                                    border.color: root.colorHairline
                                                }
                                            }
                                            contentItem: Item {
                                                Text {
                                                    id: spaceTabLabel
                                                    anchors.centerIn: parent
                                                    text: spaceTab.modelData
                                                    color: spaceTab.isActive ? AnimaTokens.textPrimary : root.colorTextSecondary
                                                    font.pixelSize: 13
                                                    font.weight: spaceTab.isActive ? Font.DemiBold : Font.Medium
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // Bit Depth PillTabs (preserves newCanvasBitDepth + bitDepthOptions)
                            RowLayout {
                                visible: root.advancedOpen
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44
                                spacing: 6

                                Label {
                                    text: qsTr("Depth")
                                    color: root.colorTextSecondary
                                    font.pixelSize: 12
                                    font.weight: Font.Medium
                                }

                                Repeater {
                                    model: root.bitDepthOptions
                                    delegate: PillButton {
                                        id: depthTab
                                        required property var modelData
                                        readonly property bool isActive: root.newCanvasBitDepth === depthTab.modelData
                                        flat: true
                                        compact: true
                                        implicitHeight: root.minTouch
                                        implicitWidth: depthTabLabel.implicitWidth + 20
                                        leftPadding: 0
                                        rightPadding: 0
                                        Accessible.name: qsTr("Bit depth %1").arg(depthTab.modelData)
                                        onClicked: root.newCanvasBitDepth = depthTab.modelData
                                        background: Item {
                                            Rectangle {
                                                anchors.centerIn: parent
                                                width: parent.width
                                                height: 27
                                                radius: AnimaTokens.radiusPill
                                                color: depthTab.isActive ? AnimaTokens.accentBlue
                                                     : depthTab.pressed ? AnimaTokens.controlFillStrong
                                                     : AnimaTokens.controlFill
                                                border.width: depthTab.isActive ? 0 : 1
                                                border.color: root.colorHairline
                                            }
                                        }
                                        contentItem: Item {
                                            Text {
                                                id: depthTabLabel
                                                anchors.centerIn: parent
                                                text: depthTab.modelData
                                                color: depthTab.isActive ? AnimaTokens.textPrimary : root.colorTextSecondary
                                                font.pixelSize: 13
                                                font.weight: depthTab.isActive ? Font.DemiBold : Font.Medium
                                            }
                                        }
                                    }
                                }

                                Item { Layout.fillWidth: true }
                            }

                            // HDR Row (Figma 12,75 378x24: "300 DPI • Linear HDR Buffer" + 42x24 switch)
                            Item {
                                visible: root.advancedOpen
                                Layout.fillWidth: true
                                Layout.preferredHeight: 44

                                RowLayout {
                                    anchors.fill: parent
                                    spacing: 8

                                    Label {
                                        Layout.fillWidth: true
                                        text: qsTr("300 DPI • Linear HDR Buffer")
                                        color: root.colorTextPrimary
                                        font.pixelSize: 15
                                        elide: Text.ElideRight
                                    }
                                    IosSwitch {
                                        Layout.preferredWidth: 42
                                        implicitWidth: 42
                                        implicitHeight: root.minTouch
                                        padding: 0
                                        spacing: 0
                                        checked: root.hdrBufferEnabled
                                        onToggled: root.hdrBufferEnabled = checked
                                        Accessible.name: qsTr("Linear HDR buffer")
                                    }
                                }
                            }
                        }
                    }

                }
            }

            // Create Canvas CTA (Figma 19,471 402x41)
            Button {
                id: createCanvasCta
                Layout.fillWidth: true
                Layout.topMargin: 12
                implicitHeight: 44
                hoverEnabled: true
                Accessible.name: qsTr("Create Canvas")
                onClicked: root.createSelectedCanvas()
                background: Item {
                    Rectangle {
                        anchors.centerIn: parent
                        width: parent.width
                        height: 41
                        radius: AnimaTokens.radiusPill
                        color: createCanvasCta.pressed ? Qt.darker(root.colorAccent, 1.15) : root.colorAccent
                    }
                }
                contentItem: Text {
                    text: qsTr("Create Canvas")
                    color: AnimaTokens.textPrimary
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }
        }
    }

    // -----------------------------------------------------------------------
    // Phone More / Settings popover (sort & filter tabs + settings hint)
    // -----------------------------------------------------------------------
    Popup {
        id: phoneMorePopup
        modal: false
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        width: Math.min(280, root.width - 32)
        x: root.width - width - 16
        y: 104
        padding: 15
        background: GlassSurface {
            cornerRadius: AnimaTokens.radiusPopover
            surfaceColor: root.colorSurfacePopover
            shadowColor: AnimaTokens.popoverShadow
            shadowRadius: AnimaTokens.popoverShadowRadius
            shadowOffsetY: AnimaTokens.popoverShadowOffsetY
        }
        contentItem: ColumnLayout {
            spacing: 8

            Label {
                text: qsTr("Sort & Filter")
                color: root.colorTextSecondary
                font.pixelSize: 12
                font.weight: Font.Medium
                Layout.fillWidth: true
            }
            Repeater {
                model: root.filterTabs
                delegate: PillButton {
                    id: phoneFilterTab
                    required property var modelData
                    readonly property bool isActive: root.activeFilter === phoneFilterTab.modelData.id
                    Layout.fillWidth: true
                    flat: true
                    compact: true
                    implicitHeight: root.minTouch
                    text: phoneFilterTab.modelData.label
                    Accessible.name: qsTr("Filter: %1").arg(phoneFilterTab.modelData.label)
                    onClicked: root.activeFilter = phoneFilterTab.modelData.id
                    background: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: parent.width
                            height: 27
                            radius: AnimaTokens.radiusPill
                            color: phoneFilterTab.isActive ? AnimaTokens.accentBlue
                                 : phoneFilterTab.pressed ? AnimaTokens.controlFillStrong
                                 : AnimaTokens.controlFill
                            border.width: phoneFilterTab.isActive ? 0 : 1
                            border.color: root.colorHairline
                        }
                    }
                    contentItem: Item {
                        Text {
                            anchors.centerIn: parent
                            text: phoneFilterTab.modelData.label
                            color: phoneFilterTab.isActive ? AnimaTokens.textPrimary : root.colorTextSecondary
                            font.pixelSize: 13
                            font.weight: phoneFilterTab.isActive ? Font.DemiBold : Font.Medium
                        }
                    }
                }
            }
        }
    }
}
