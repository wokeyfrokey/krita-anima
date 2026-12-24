/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Tabbed transient Color Studio popover for Phase 4 (Disc, Square, Harmony, Palettes).
 * Figma 02_Tablet / ColorStudioPopover (node 1:500): 300x368 glass popover,
 * 15dp inset, header (15dp SemiBold title + actions), PillTab strip (27dp
 * visual, 44dp hit), 160dp Color Disc, 31dp Hex Readout row and a 40dp
 * "Detach Mini-Palette" toggle row. Supports detachable mini-palette in
 * expanded (tablet/desktop) mode and swipe-down bottom sheet layout in
 * compact (phone) mode.
 */
Item {
    id: root

    property var colorFacade: null
    property real uiScale: 1.0
    property int contextualBottomMargin: 24
    readonly property bool isCompact: width < 600
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property var tabs: ["Disc", "Square", "Harmony", "Palettes"]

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
    //! Figma "Hex Readout": foreground color as canonical #RRGGBB string.
    readonly property string foregroundHex: {
        if (!colorFacade)
            return ""
        return colorFacade.foregroundColor.toString().toUpperCase()
    }

    Popup {
        id: studioPopup
        visible: root.colorFacade ? root.colorFacade.popoverOpen : false
        modal: false
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        // Figma ColorStudioPopover: 300x368.
        width: root.isCompact ? root.width : 300
        height: root.isCompact ? Math.min(520, root.height * 0.72) : 368
        x: root.isCompact ? 0 : root.width - width - AnimaTokens.spaceLg
        y: root.isCompact ? root.height - height : (AnimaTokens.spaceLg + AnimaTokens.topBarHeight + AnimaTokens.spaceMd)
        padding: AnimaTokens.spaceLg

        onClosed: {
            if (root.colorFacade && root.colorFacade.popoverOpen) {
                root.colorFacade.dismissOnCanvasTouch()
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

        // Figma "Glass / Popover & Drawer": surface-popover #242426f0, corner
        // 16, blur 32 + shadow #00000073 offset (0,16) radius 40.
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

            // Compact phone swipe-down drag handle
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
                            studioPopup.close()
                        }
                    }
                }
            }

            // Figma "Popover Header": 18dp visual row, title left, actions right.
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 18

                Label {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Color Studio")
                    color: root.colorTextPrimary
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                RowLayout {
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0

                    // Foreground / Background swap chip (44dp hit, 36dp visual).
                    Button {
                        implicitWidth: root.minTouch
                        implicitHeight: root.minTouch
                        padding: 0
                        hoverEnabled: true
                        Accessible.name: qsTr("Swap Colors")
                        onClicked: {
                            if (root.colorFacade) {
                                root.colorFacade.swapColors()
                            }
                        }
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
                            Rectangle {
                                width: 16
                                height: 16
                                radius: 8
                                x: 22
                                y: 22
                                color: root.colorFacade ? root.colorFacade.backgroundColor : AnimaTokens.textPrimary
                                border.width: 1
                                border.color: root.colorHairline
                            }
                            Rectangle {
                                width: 20
                                height: 20
                                radius: 10
                                x: 12
                                y: 12
                                color: root.colorFacade ? root.colorFacade.foregroundColor : root.colorAccent
                                border.width: 1.5
                                border.color: AnimaTokens.textPrimary
                            }
                        }
                    }

                    Button {
                        implicitWidth: root.minTouch
                        implicitHeight: root.minTouch
                        hoverEnabled: true
                        Accessible.name: qsTr("Close Color Studio")
                        onClicked: studioPopup.close()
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

            // Figma "Tabs": PillTab strip (27dp visual pill, 44dp hit).
            Item {
                Layout.fillWidth: true
                Layout.preferredHeight: 27

                Row {
                    anchors.left: parent.left
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Repeater {
                        model: root.tabs
                        delegate: PillButton {
                            id: colorTab
                            flat: true
                            compact: true
                            text: modelData
                            leftPadding: 10
                            rightPadding: 10
                            active: root.colorFacade ? root.colorFacade.activeTab === modelData : modelData === "Disc"
                            Accessible.name: qsTr("%1 tab").arg(modelData)
                            onClicked: {
                                if (root.colorFacade) {
                                    root.colorFacade.activeTab = modelData
                                }
                            }
                            background: Item {
                                Rectangle {
                                    anchors.centerIn: parent
                                    width: parent.width
                                    height: 27
                                    radius: AnimaTokens.radiusPill
                                    color: colorTab.active ? AnimaTokens.accentBlue
                                         : colorTab.pressed ? AnimaTokens.controlFillStrong
                                         : AnimaTokens.controlFill
                                    border.width: colorTab.active ? 0 : 1
                                    border.color: root.colorHairline
                                }
                            }
                            contentItem: Item {
                                implicitWidth: ctLabel.implicitWidth
                                implicitHeight: ctLabel.implicitHeight
                                Text {
                                    id: ctLabel
                                    anchors.centerIn: parent
                                    text: colorTab.text
                                    color: colorTab.active ? AnimaTokens.textPrimary : root.colorTextSecondary
                                    font.pixelSize: 13
                                    font.weight: colorTab.active ? Font.DemiBold : Font.Medium
                                }
                            }
                        }
                    }
                }
            }

            // Figma "Color Wheel Wrap": 270x172 host, 160x160 Color Disc.
            Item {
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 172

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8

                    // Swatch grid shown in Palettes tab and Harmony preview
                    GridLayout {
                        Layout.fillWidth: true
                        columns: 4
                        rowSpacing: 8
                        columnSpacing: 8
                        visible: root.colorFacade && (root.colorFacade.activeTab === "Palettes" || root.colorFacade.activeTab === "Harmony")

                        Repeater {
                            model: !root.colorFacade ? []
                                 : (root.colorFacade.activeTab === "Harmony" ? root.colorFacade.harmonyColors() : root.colorFacade.paletteSwatches)
                            delegate: Button {
                                Layout.fillWidth: true
                                implicitHeight: root.minTouch
                                onClicked: {
                                    if (root.colorFacade) {
                                        root.colorFacade.foregroundColor = modelData
                                    }
                                }
                                background: Rectangle {
                                    radius: AnimaTokens.radiusButton
                                    color: modelData
                                    border.width: 1
                                    border.color: root.colorHairline
                                }
                            }
                        }
                    }

                    // Interactive HSV picker (Batch 18): Disc tab = hue ring +
                    // inner SV square; Square tab = large SV square + hue slider.
                    // Both write live through colorFacade.setColorHsv(), so the
                    // TopBar color dot, FG/BG chip and mini-palette sync instantly.
                    Item {
                        id: pickerArea
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        Layout.minimumHeight: 172
                        visible: !root.colorFacade || root.colorFacade.activeTab === "Disc" || root.colorFacade.activeTab === "Square"

                        readonly property bool discMode: !root.colorFacade || root.colorFacade.activeTab === "Disc"
                        property real hueDeg: 217
                        property real sat: 0.5
                        property real val: 1.0

                        function syncFromFacade() {
                            if (!root.colorFacade)
                                return
                            hueDeg = root.colorFacade.currentHue()
                            sat = root.colorFacade.currentSaturation()
                            val = root.colorFacade.currentValue()
                        }
                        function pushColor(h, s, v) {
                            hueDeg = h
                            sat = s
                            val = v
                            if (root.colorFacade) {
                                const css = root.colorFacade.foregroundColor.toString()
                                const alpha = css.length === 9 ? parseInt(css.substring(1, 3), 16) / 255 : 1.0
                                root.colorFacade.setColorHsv(h, s, v, alpha)
                            }
                        }

                        Component.onCompleted: syncFromFacade()

                        Connections {
                            target: root.colorFacade
                            function onForegroundColorChanged() { pickerArea.syncFromFacade() }
                        }

                        // --- Disc layout: 160dp ring with SV square inset ---
                        Item {
                            anchors.centerIn: parent
                            width: 160
                            height: 160
                            visible: pickerArea.discMode

                            Canvas {
                                id: hueRing
                                anchors.fill: parent
                                onPaint: {
                                    const ctx = getContext("2d")
                                    ctx.reset()
                                    const cx = width / 2
                                    const cy = height / 2
                                    const r = cx - 9
                                    ctx.lineWidth = 18
                                    for (let deg = 0; deg < 360; deg += 2) {
                                        ctx.beginPath()
                                        ctx.arc(cx, cy, r, (deg - 91) * Math.PI / 180, (deg + 2 - 90) * Math.PI / 180)
                                        ctx.strokeStyle = Qt.hsla(deg / 360, 1.0, 0.5, 1.0)
                                        ctx.stroke()
                                    }
                                }
                            }

                            Rectangle {
                                width: 22
                                height: 22
                                radius: 11
                                readonly property real ang: (pickerArea.hueDeg - 90) * Math.PI / 180
                                x: 80 + Math.cos(ang) * 71 - width / 2
                                y: 80 + Math.sin(ang) * 71 - height / 2
                                color: Qt.hsla(pickerArea.hueDeg / 360, 1.0, 0.5, 1.0)
                                border.width: 2
                                border.color: AnimaTokens.textPrimary
                            }

                            MouseArea {
                                anchors.fill: parent
                                property bool ringDrag: false
                                onPressed: (mouse) => { ringDrag = handleRing(mouse.x, mouse.y) }
                                onPositionChanged: (mouse) => {
                                    if (ringDrag)
                                        handleRing(mouse.x, mouse.y)
                                }
                                onReleased: ringDrag = false
                                function handleRing(mx, my) {
                                    const dx = mx - 80
                                    const dy = my - 80
                                    const dist = Math.sqrt(dx * dx + dy * dy)
                                    if (dist < 54 || dist > 88)
                                        return false
                                    const deg = (Math.atan2(dy, dx) * 180 / Math.PI + 90 + 360) % 360
                                    pickerArea.pushColor(deg, pickerArea.sat, pickerArea.val)
                                    return true
                                }
                            }

                            SvPicker {
                                anchors.centerIn: parent
                                width: 100
                                height: 100
                                hueDeg: pickerArea.hueDeg
                                sat: pickerArea.sat
                                val: pickerArea.val
                                onDragged: (s, v) => pickerArea.pushColor(pickerArea.hueDeg, s, v)
                            }
                        }

                        // --- Square layout: large SV square + hue slider ---
                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8
                            visible: !pickerArea.discMode

                            SvPicker {
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                Layout.minimumHeight: 110
                                hueDeg: pickerArea.hueDeg
                                sat: pickerArea.sat
                                val: pickerArea.val
                                onDragged: (s, v) => pickerArea.pushColor(pickerArea.hueDeg, s, v)
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                CapsuleSlider {
                                    Layout.fillWidth: true
                                    implicitHeight: root.minTouch
                                    from: 0
                                    to: 360
                                    stepSize: 1
                                    value: pickerArea.hueDeg
                                    Accessible.name: qsTr("Hue")
                                    onMoved: pickerArea.pushColor(value, pickerArea.sat, pickerArea.val)
                                }

                                Rectangle {
                                    width: 28
                                    height: 28
                                    radius: 6
                                    color: root.colorFacade ? root.colorFacade.foregroundColor
                                                            : Qt.hsla(pickerArea.hueDeg / 360, pickerArea.sat, pickerArea.val, 1.0)
                                    border.width: 1
                                    border.color: root.colorHairline
                                }
                            }
                        }
                    }
                }
            }

            // Figma "Hex Readout": 270x31 card with HEX value and sRGB tag.
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 31
                radius: AnimaTokens.radiusButton
                color: root.colorSurfaceCard
                border.width: 1
                border.color: root.colorHairline

                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("HEX ") + (root.foregroundHex.length > 0 ? root.foregroundHex : "—")
                    color: root.colorTextPrimary
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    font.features: ({ tnum: true })
                }

                Label {
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("sRGB")
                    color: root.colorTextSecondary
                    font.pixelSize: 12
                }
            }

            // Figma "Detach Mini-Palette": 270x40 row with ToggleSwitch.
            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 40
                radius: AnimaTokens.radiusButton
                color: root.colorSurfaceCard
                border.width: 1
                border.color: root.colorHairline

                Label {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: qsTr("Detach Mini-Palette")
                    color: root.colorTextPrimary
                    font.pixelSize: 13
                }

                IosSwitch {
                    anchors.right: parent.right
                    anchors.rightMargin: 8
                    anchors.verticalCenter: parent.verticalCenter
                    width: root.minTouch
                    height: root.minTouch
                    padding: 0
                    rightPadding: 1
                    text: ""
                    checked: root.colorFacade ? root.colorFacade.miniPaletteDetached : false
                    onToggled: if (root.colorFacade) root.colorFacade.miniPaletteDetached = checked
                    Accessible.name: qsTr("Detach Mini-Palette")
                }
            }
        }
    }

    // Detachable floating mini-palette (tablet / desktop expanded mode only)
    Rectangle {
        id: miniPalette
        visible: !root.isCompact && root.colorFacade && root.colorFacade.miniPaletteDetached
        width: 224
        height: 60
        radius: 30
        x: Math.max(16, root.width - width - 24)
        y: Math.max(16, root.height - height - root.contextualBottomMargin)
        color: root.colorSurfacePopover
        border.width: 1
        border.color: root.colorHairline

        DragHandler {
            target: miniPalette
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 6

            Repeater {
                model: root.colorFacade ? root.colorFacade.paletteSwatches.slice(0, 4) : []
                delegate: Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    onClicked: {
                        if (root.colorFacade) {
                            root.colorFacade.foregroundColor = modelData
                        }
                    }
                    background: Rectangle {
                        radius: 22
                        color: modelData
                        border.width: 1
                        border.color: root.colorHairline
                    }
                }
            }
        }
    }

    //! Reusable Saturation/Value square: white→transparent horizontal over
    //! transparent→black vertical atop the pure-hue base, with a draggable
    //! thumb. All channel math is Qt.hsla/Qt.rgba so no hex literals enter.
    component SvPicker: Rectangle {
        id: sv
        required property real hueDeg
        required property real sat
        required property real val
        signal dragged(real s, real v)
        radius: 8
        color: Qt.hsla(hueDeg / 360, 1.0, 0.5, 1.0)
        border.width: 1
        border.color: root.colorHairline

        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 1) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0) }
            }
        }
        Rectangle {
            anchors.fill: parent
            radius: parent.radius
            gradient: Gradient {
                orientation: Gradient.Vertical
                GradientStop { position: 0.0; color: Qt.rgba(0, 0, 0, 0) }
                GradientStop { position: 1.0; color: Qt.rgba(0, 0, 0, 1) }
            }
        }

        Rectangle {
            width: 16
            height: 16
            radius: 8
            x: sv.sat * (sv.width - width)
            y: (1 - sv.val) * (sv.height - height)
            color: "transparent"
            border.width: 2
            border.color: AnimaTokens.textPrimary
        }

        MouseArea {
            anchors.fill: parent
            onPressed: (mouse) => handle(mouse.x, mouse.y)
            onPositionChanged: (mouse) => handle(mouse.x, mouse.y)
            function handle(mx, my) {
                sv.dragged(Math.max(0, Math.min(1, mx / width)),
                           1 - Math.max(0, Math.min(1, my / height)))
            }
        }
    }
}
