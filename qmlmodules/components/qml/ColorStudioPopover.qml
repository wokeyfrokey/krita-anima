/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * Tabbed transient Color Studio popover for Phase 4 (Disc, Square, Harmony, Palettes).
 * Supports detachable mini-palette in expanded (tablet/desktop) mode and
 * swipe-down bottom sheet layout in compact (phone) mode.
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

    Popup {
        id: studioPopup
        visible: root.colorFacade ? root.colorFacade.popoverOpen : false
        modal: false
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        width: root.isCompact ? root.width : 300
        height: root.isCompact ? Math.min(520, root.height * 0.72) : 432
        x: root.isCompact ? 0 : root.width - width - 16
        y: root.isCompact ? root.height - height : 64
        padding: 12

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

        background: GlassSurface { radius: 18 }

        ColumnLayout {
            anchors.fill: parent
            spacing: 10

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

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                // Foreground / Background swap chip
                Button {
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    Accessible.name: qsTr("Swap Colors")
                    onClicked: {
                        if (root.colorFacade) {
                            root.colorFacade.swapColors()
                        }
                    }
                    background: Rectangle {
                        radius: 10
                        color: root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline
                    }
                    contentItem: Item {
                        Rectangle {
                            width: 18
                            height: 18
                            radius: 9
                            x: 16
                            y: 16
                            color: root.colorFacade ? root.colorFacade.backgroundColor : AnimaTokens.textPrimary
                            border.width: 1
                            border.color: root.colorHairline
                        }
                        Rectangle {
                            width: 20
                            height: 20
                            radius: 10
                            x: 8
                            y: 8
                            color: root.colorFacade ? root.colorFacade.foregroundColor : root.colorAccent
                            border.width: 1.5
                            border.color: AnimaTokens.textPrimary
                        }
                    }
                }

                Label {
                    text: qsTr("Color")
                    color: root.colorTextPrimary
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                    Layout.fillWidth: true
                }

                Button {
                    visible: !root.isCompact
                    text: (root.colorFacade && root.colorFacade.miniPaletteDetached) ? qsTr("Docked") : qsTr("Detach")
                    implicitHeight: root.minTouch
                    onClicked: {
                        if (root.colorFacade) {
                            root.colorFacade.miniPaletteDetached = !root.colorFacade.miniPaletteDetached
                        }
                    }
                    background: Rectangle {
                        radius: 10
                        color: (root.colorFacade && root.colorFacade.miniPaletteDetached) ? root.accentTint : root.colorSurfaceCard
                        border.width: 1
                        border.color: root.colorHairline
                    }
                    contentItem: Label {
                        text: parent.text
                        color: root.colorTextPrimary
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        leftPadding: 10
                        rightPadding: 10
                    }
                }

                Button {
                    text: qsTr("×")
                    implicitWidth: root.minTouch
                    implicitHeight: root.minTouch
                    Accessible.name: qsTr("Close Color Studio")
                    onClicked: studioPopup.close()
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

            // Tab bar: Disc | Square | Harmony | Palettes
            RowLayout {
                Layout.fillWidth: true
                spacing: 4

                Repeater {
                    model: root.tabs
                    delegate: Button {
                        Layout.fillWidth: true
                        implicitHeight: root.minTouch
                        readonly property bool active: root.colorFacade ? root.colorFacade.activeTab === modelData : modelData === "Disc"
                        onClicked: {
                            if (root.colorFacade) {
                                root.colorFacade.activeTab = modelData
                            }
                        }
                        background: Rectangle {
                            radius: 10
                            color: parent.active ? root.accentTint : "transparent"
                        }
                        contentItem: Label {
                            text: modelData
                            color: parent.active ? root.colorTextPrimary : root.colorTextSecondary
                            font.pixelSize: 12
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }

            // Active Tab Content (color-managed GL backend attaches in host)
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                radius: 14
                color: root.colorSurfaceCard
                border.width: 1
                border.color: root.colorHairline

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 12

                    Label {
                        text: (root.colorFacade ? root.colorFacade.activeTab : "Disc") + qsTr(" Selector")
                        color: root.colorTextSecondary
                        font.pixelSize: 12
                        visible: !root.colorFacade || root.colorFacade.activeTab !== "Palettes"
                    }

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
                                    radius: 10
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

                        // --- Disc layout: 168dp ring with SV square inset ---
                        Item {
                            anchors.centerIn: parent
                            width: 168
                            height: 168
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
                                x: 84 + Math.cos(ang) * 75 - width / 2
                                y: 84 + Math.sin(ang) * 75 - height / 2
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
                                    const dx = mx - 84
                                    const dy = my - 84
                                    const dist = Math.sqrt(dx * dx + dy * dy)
                                    if (dist < 58 || dist > 96)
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

                    Item { Layout.fillHeight: true }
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
