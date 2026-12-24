/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Transient Actions / Settings popover for v1.0.0 Core UI.
 * Tabs: Canvas | Share/Export | Prefs.
 * Converts to a bottom sheet when width < 600dp.
 */
PopoverCard {
    id: root

    property var actionsFacade: null
    property var legacyDialogBridge: null
    property var toolOptionsFacade: null
    property var studioModeFacade: null
    property var setupWizardFacade: null
    property var topBarFacade: null
    property var brushModel: null
    property real uiScale: actionsFacade ? actionsFacade.uiScale : 1.0
    property bool metadataOpen: false
    readonly property bool isCompact: parent ? parent.width < 600 : false
    readonly property bool isDesktopWide: parent ? parent.width >= 1280 : false
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    // Viewport safe margin (16) + TopBar (46) + popover gap (12).
    readonly property int popoverTopGap: AnimaTokens.spaceLg + AnimaTokens.topBarHeight + AnimaTokens.spaceMd
    readonly property var tabs: ["Canvas", "Export", "Prefs"]

    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    //! Accent-derived press/active tints computed from AnimaTokens.accentBlue so
    //! no literal hex is introduced (translucent-accent values are shared with
    //! out-of-scope files and cannot be minted as canonical tokens).
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)

    visible: actionsFacade ? actionsFacade.popoverOpen : false
    modal: false
    focus: true
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    width: isCompact ? (parent ? parent.width : 300) : Math.min(parent ? parent.width - AnimaTokens.spaceLg * 2 : 384, Math.round(300 * uiScale))
    height: isCompact
            ? Math.min(parent ? parent.height - 72 : 520, Math.round(520 * uiScale))
            : Math.min(parent ? parent.height - root.popoverTopGap - AnimaTokens.spaceLg : 620, Math.round(540 * uiScale))
    x: isCompact ? 0 : AnimaTokens.spaceLg
    y: isCompact ? (parent ? parent.height - height : 0) : root.popoverTopGap
    // Unified popover chrome: 16dp outer padding (spaceLg).
    padding: AnimaTokens.spaceLg

    onClosed: {
        if (root.actionsFacade && root.actionsFacade.popoverOpen) {
            root.actionsFacade.dismiss()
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

        // Figma "Popover Header": 18dp visual row, title left, close icon right.
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 18

            Label {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: qsTr("Actions")
                color: root.colorTextPrimary
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

            Button {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: root.minTouch
                implicitHeight: root.minTouch
                hoverEnabled: true
                Accessible.name: qsTr("Close Actions Popover")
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

        // Figma "Tabs": left-aligned PillTabs (27dp visual pill, 44dp hit).
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 27

            Row {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                spacing: 6

                Repeater {
                    model: root.tabs
                    delegate: PillButton {
                        id: actionTab
                        flat: true
                        compact: true
                        text: modelData
                        leftPadding: 14
                        rightPadding: 14
                        active: root.actionsFacade ? root.actionsFacade.activeTab === modelData : modelData === "Canvas"
                        Accessible.name: qsTr("%1 tab").arg(modelData)
                        onClicked: {
                            if (root.actionsFacade) {
                                root.actionsFacade.activeTab = modelData
                            }
                        }
                        background: Item {
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width
                                height: 27
                                radius: AnimaTokens.radiusPill
                                color: actionTab.active ? AnimaTokens.accentBlue
                                     : actionTab.pressed ? AnimaTokens.controlFillStrong
                                     : AnimaTokens.controlFill
                                border.width: actionTab.active ? 0 : 1
                                border.color: root.colorHairline
                            }
                        }
                        contentItem: Item {
                            implicitWidth: tabLabel.implicitWidth
                            implicitHeight: tabLabel.implicitHeight
                            Text {
                                id: tabLabel
                                anchors.centerIn: parent
                                text: actionTab.text
                                color: actionTab.active ? AnimaTokens.textPrimary : root.colorTextSecondary
                                font.pixelSize: 13
                                font.weight: actionTab.active ? Font.DemiBold : Font.Medium
                            }
                        }
                    }
                }
            }
        }

        // Canvas Tab
        Flickable {
            visible: !root.actionsFacade || root.actionsFacade.activeTab === "Canvas"
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: canvasCol.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            ColumnLayout {
                id: canvasCol
                width: parent.width
                spacing: 8

            PillButton {
                flat: true
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Save")
                Accessible.name: qsTr("Save document")
                onClicked: if (root.actionsFacade) root.actionsFacade.saveDocument()
            }
            PillButton {

                flat: true
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Crop / Resize Canvas")
                onClicked: if (root.actionsFacade) root.actionsFacade.requestCropResize()
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                PillButton {
                    flat: true
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: qsTr("Flip Horizontal")
                    onClicked: if (root.actionsFacade) root.actionsFacade.flipHorizontal()
                }
                PillButton {
                    flat: true
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: qsTr("Flip Vertical")
                    onClicked: if (root.actionsFacade) root.actionsFacade.flipVertical()
                }
            }
            PillButton {
                flat: true
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Canvas Information")
                Accessible.name: qsTr("Canvas information and document metadata")
                onClicked: if (root.actionsFacade) root.actionsFacade.requestCanvasInfo()
            }
            // Editable metadata sheet (Title / Author / Notes) — Batch 18 parity.
            PillButton {
                flat: true
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: root.metadataOpen ? qsTr("Hide Metadata Editor") : qsTr("Edit Metadata…")
                Accessible.name: qsTr("Toggle document metadata editor")
                onClicked: root.metadataOpen = !root.metadataOpen
            }
            ColumnLayout {
                visible: root.metadataOpen
                Layout.fillWidth: true
                spacing: 6

                Repeater {
                    model: [
                        { key: "title",  label: qsTr("Title") },
                        { key: "author", label: qsTr("Author") },
                        { key: "notes",  label: qsTr("Notes") }
                    ]
                    delegate: ColumnLayout {
                        required property var modelData
                        required property int index
                        Layout.fillWidth: true
                        spacing: 2

                        Label {
                            text: modelData.label
                            color: root.colorTextSecondary
                            font.pixelSize: 11
                        }
                        TextField {
                            Layout.fillWidth: true
                            implicitHeight: root.minTouch
                            placeholderText: modelData.label
                            font.pixelSize: 13
                            color: root.colorTextPrimary
                            Accessible.name: modelData.label
                            text: root.actionsFacade
                                    ? (modelData.key === "title" ? root.actionsFacade.docTitle
                                       : modelData.key === "author" ? root.actionsFacade.docAuthor
                                       : root.actionsFacade.docNotes)
                                    : ""
                            onTextChanged: {
                                if (!root.actionsFacade)
                                    return
                                if (modelData.key === "title") root.actionsFacade.docTitle = text
                                else if (modelData.key === "author") root.actionsFacade.docAuthor = text
                                else root.actionsFacade.docNotes = text
                            }
                            background: Rectangle {
                                radius: 10
                                color: root.colorSurfaceCard
                                border.width: 1
                                border.color: root.colorHairline
                            }
                        }
                    }
                }

                PillButton {
                    flat: false
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: qsTr("Save Metadata")
                    Accessible.name: qsTr("Save document metadata")
                    onClicked: {
                        if (root.actionsFacade) {
                            root.actionsFacade.saveDocumentMetadata()
                        }
                        root.metadataOpen = false
                    }
                }
            }
            // Studio mode switcher (Draw | Anim | Comic): keeps mode switching
            // reachable on phone through More > Actions while the Figma
            // PhoneTopBar (1:532) shows Gallery / Undo+Redo / More.
            Label {
                visible: Boolean(root.studioModeFacade && root.studioModeFacade.v2ModesEnabled)
                Layout.fillWidth: true
                text: qsTr("Studio Mode")
                color: root.colorTextSecondary
                font.pixelSize: 12
            }
            RowLayout {
                visible: Boolean(root.studioModeFacade && root.studioModeFacade.v2ModesEnabled)
                Layout.fillWidth: true
                spacing: 8
                Repeater {
                    model: [
                        { id: 0, label: qsTr("Draw") },
                        { id: 1, label: qsTr("Anim") },
                        { id: 2, label: qsTr("Comic") }
                    ]
                    delegate: PillButton {
                        id: studioModeTab
                        required property var modelData
                        readonly property bool isActive: Boolean(root.studioModeFacade && root.studioModeFacade.activeMode === modelData.id)
                        Layout.fillWidth: true
                        flat: true
                        compact: true
                        implicitHeight: root.minTouch
                        leftPadding: 0
                        rightPadding: 0
                        Accessible.name: qsTr("%1 mode").arg(modelData.label)
                        onClicked: if (root.studioModeFacade) root.studioModeFacade.activeMode = modelData.id
                        background: Item {
                            Rectangle {
                                anchors.centerIn: parent
                                width: parent.width
                                height: 27
                                radius: AnimaTokens.radiusPill
                                color: studioModeTab.isActive ? AnimaTokens.accentBlue
                                     : studioModeTab.pressed ? AnimaTokens.controlFillStrong
                                     : AnimaTokens.controlFill
                                border.width: studioModeTab.isActive ? 0 : 1
                                border.color: root.colorHairline
                            }
                        }
                        contentItem: Item {
                            Text {
                                anchors.centerIn: parent
                                text: modelData.label
                                color: studioModeTab.isActive ? AnimaTokens.textPrimary : root.colorTextSecondary
                                font.pixelSize: 13
                                font.weight: studioModeTab.isActive ? Font.DemiBold : Font.Medium
                            }
                        }
                    }
                }
            }
            // Touch entry into Canvas-Only mode (exit stays the floating pill).
            PillButton {
                flat: true
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Canvas Only")
                Accessible.name: qsTr("Enter canvas only mode")
                onClicked: {
                    if (root.topBarFacade) {
                        root.topBarFacade.canvasOnly = true
                    }
                    root.close()
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                PillButton {
                    flat: true
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: qsTr("⟲ 90°")
                    Accessible.name: qsTr("Rotate canvas counter-clockwise")
                    onClicked: if (root.actionsFacade) root.actionsFacade.rotateCanvas(-90)
                }
                PillButton {
                    flat: true
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: qsTr("⟳ 90°")
                    Accessible.name: qsTr("Rotate canvas clockwise")
                    onClicked: if (root.actionsFacade) root.actionsFacade.rotateCanvas(90)
                }
                PillButton {
                    flat: true
                    implicitHeight: root.minTouch
                    text: qsTr("Reset")
                    Accessible.name: qsTr("Reset canvas rotation")
                    onClicked: if (root.actionsFacade) root.actionsFacade.rotateCanvas(0)
                }
            }
            PillButton {
                flat: true
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Tool Options…")
                onClicked: {
                    if (root.toolOptionsFacade) {
                        root.toolOptionsFacade.popoverOpen = true
                    }
                    root.close()
                }
            }
            PillButton {
                flat: true
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Brush Library…")
                onClicked: {
                    if (root.brushModel) {
                        root.brushModel.popoverOpen = true
                    }
                    root.close()
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                PillButton {
                    flat: true
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: qsTr("Select…")
                    onClicked: {
                        if (root.topBarFacade) {
                            root.topBarFacade.toggleSelection()
                        }
                        root.close()
                    }
                }
                PillButton {
                    flat: true
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: qsTr("Transform…")
                    onClicked: {
                        if (root.topBarFacade) {
                            root.topBarFacade.toggleTransform()
                        }
                        root.close()
                    }
                }
            }
            IosSwitch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Reference Window")
                checked: root.actionsFacade ? root.actionsFacade.referenceVisible : false
                onToggled: if (root.actionsFacade) root.actionsFacade.referenceVisible = checked
            }
            IosSwitch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Guides & Assistants")
                checked: root.actionsFacade ? root.actionsFacade.guidesVisible : false
                onToggled: if (root.actionsFacade) root.actionsFacade.guidesVisible = checked
            }
            IosSwitch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Soft Proof / Gamut Warning")
                checked: root.actionsFacade ? root.actionsFacade.softProofEnabled : false
                onToggled: if (root.actionsFacade) root.actionsFacade.softProofEnabled = checked
            }
            }
        }

        // Share / Export Tab
        Flickable {
            visible: root.actionsFacade && root.actionsFacade.activeTab === "Export"
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: exportCol.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            ColumnLayout {
                id: exportCol
                width: parent.width
                spacing: 8

            PillButton {
                flat: true
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Save")
                Accessible.name: qsTr("Save document")
                onClicked: if (root.actionsFacade) root.actionsFacade.saveDocument()
            }
            IosSwitch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Transparent Background")
                checked: root.actionsFacade ? root.actionsFacade.transparentBackground : false
                onToggled: if (root.actionsFacade) root.actionsFacade.transparentBackground = checked
            }

            Repeater {
                model: [
                    { fmt: "png", label: qsTr("Export PNG") },
                    { fmt: "jpg", label: qsTr("Export JPG") },
                    { fmt: "psd", label: qsTr("Export PSD") },
                    { fmt: "kra", label: qsTr("Export KRA") }
                ]
                delegate: Button {
                    Layout.fillWidth: true
                    implicitHeight: root.minTouch
                    text: modelData.label
                    onClicked: if (root.actionsFacade) root.actionsFacade.exportDocument(modelData.fmt)
                }
            }
            }
        }

        // Prefs Tab
        Flickable {
            visible: root.actionsFacade && root.actionsFacade.activeTab === "Prefs"
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentHeight: prefsCol.implicitHeight
            boundsBehavior: Flickable.StopAtBounds
            clip: true

            ColumnLayout {
                id: prefsCol
                width: parent.width
                spacing: 8

            IosSwitch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Right-Hand Thumb Sidebar")
                checked: root.actionsFacade ? root.actionsFacade.sidebarOnRight : false
                onToggled: if (root.actionsFacade) root.actionsFacade.sidebarOnRight = checked
            }
            IosSwitch {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Touch Gestures (2/3/4-Finger)")
                checked: root.actionsFacade ? root.actionsFacade.touchGesturesEnabled : true
                onToggled: if (root.actionsFacade) root.actionsFacade.touchGesturesEnabled = checked
            }
            IosSwitch {
                visible: root.isDesktopWide
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Pin Panels on Wide Screens")
                checked: root.actionsFacade ? root.actionsFacade.pinDesktopPanels : false
                onToggled: if (root.actionsFacade) root.actionsFacade.pinDesktopPanels = checked
            }
            PillButton {
                flat: true
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Stylus Pressure Curve…")
                onClicked: if (root.actionsFacade) root.actionsFacade.openPressureCurve()
            }
            PillButton {
                flat: true
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                text: qsTr("Re-run Setup Wizard")
                onClicked: {
                    if (root.setupWizardFacade) {
                        root.setupWizardFacade.resetWizard()
                    }
                    root.close()
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: root.colorHairline
            }

            // UI Scale (75% - 150%, default 100%)
            Label {
                text: qsTr("UI Scale: ") + Math.round((root.actionsFacade ? root.actionsFacade.uiScale : 1.0) * 100) + "%"
                color: root.colorTextPrimary
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            CapsuleSlider {
                Layout.fillWidth: true
                implicitHeight: root.minTouch
                from: 0.75
                to: 1.50
                stepSize: 0.05
                value: root.actionsFacade ? root.actionsFacade.uiScale : 1.0
                Accessible.name: qsTr("UI Scale")
                onMoved: if (root.actionsFacade) root.actionsFacade.setUiScale(value)
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Repeater {
                    model: [
                        { val: 0.75, label: "75%" },
                        { val: 1.00, label: "100%" },
                        { val: 1.25, label: "125%" },
                        { val: 1.50, label: "150%" }
                    ]
                    delegate: Button {
                        readonly property bool active: root.actionsFacade && Math.abs(root.actionsFacade.uiScale - modelData.val) < 0.025
                        Layout.fillWidth: true
                        implicitHeight: root.minTouch
                        onClicked: if (root.actionsFacade) root.actionsFacade.setUiScale(modelData.val)
                        background: Rectangle {
                            radius: 10
                            color: parent.active ? root.accentTint : root.colorSurfaceCard
                            border.width: 1
                            border.color: parent.active ? AnimaTokens.accentBlue : root.colorHairline
                        }
                        contentItem: Label {
                            text: modelData.label
                            color: parent.active ? AnimaTokens.accentBlue : root.colorTextPrimary
                            font.pixelSize: 12
                            font.weight: parent.active ? Font.DemiBold : Font.Normal
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            Rectangle {
                Layout.fillWidth: true
                height: 1
                color: root.colorHairline
            }

            Label {
                text: qsTr("More Krita Tools & Settings…")
                color: root.colorTextSecondary
                font.pixelSize: 12
                font.weight: Font.Medium
            }

            Flickable {
                Layout.fillWidth: true
                Layout.preferredHeight: 132
                contentHeight: legacyCol.implicitHeight
                clip: true

                ColumnLayout {
                    id: legacyCol
                    width: parent.width
                    spacing: 4

                    Repeater {
                        model: [
                            { id: "configure",    label: qsTr("Configure Krita…") },
                            { id: "layer_props",  label: qsTr("Layer Properties…") },
                            { id: "layer_styles", label: qsTr("Layer Styles…") },
                            { id: "resources",    label: qsTr("Resource Manager…") },
                            { id: "gradient",     label: qsTr("Gradient Editor…") },
                            { id: "pattern",      label: qsTr("Pattern Selector…") },
                            { id: "anim_render",  label: qsTr("Animation Renderer…") },
                            { id: "color_mgmt",   label: qsTr("Color Management…") },
                            { id: "tablet_test",  label: qsTr("Tablet Tester…") }
                        ]
                        delegate: Button {
                            Layout.fillWidth: true
                            implicitHeight: root.minTouch
                            text: modelData.label
                            onClicked: {
                                if (!root.legacyDialogBridge) return
                                if (modelData.id === "configure") root.legacyDialogBridge.openConfigureKrita()
                                else if (modelData.id === "layer_props") root.legacyDialogBridge.openLayerProperties()
                                else if (modelData.id === "layer_styles") root.legacyDialogBridge.openLayerStyles()
                                else if (modelData.id === "resources") root.legacyDialogBridge.openResourceManager()
                                else if (modelData.id === "gradient") root.legacyDialogBridge.openGradientEditor()
                                else if (modelData.id === "pattern") root.legacyDialogBridge.openPatternSelector()
                                else if (modelData.id === "anim_render") root.legacyDialogBridge.openAnimationRenderer()
                                else if (modelData.id === "color_mgmt") root.legacyDialogBridge.openColorManagement()
                                else if (modelData.id === "tablet_test") root.legacyDialogBridge.openTabletTester()
                                root.close()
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
                                font.pixelSize: 12
                                verticalAlignment: Text.AlignVCenter
                                leftPadding: 10
                            }
                        }
                    }
                }
            }
            }
        }
    }
}
