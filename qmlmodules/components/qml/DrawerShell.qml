/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/**
 * AnimaGlass / DrawerShell — shared right-edge drawer / bottom-sheet scaffold
 * (Batch 17 consolidation of Figma 01_Components/DrawerShell, node 20:23).
 * Owns the Popup geometry (280/340dp right-edge on tablet, full-width
 * swipe-down sheet below 600dp), the glass background, the springy
 * enter/exit transition, the phone grabber, and the header row
 * (title + consumer-provided actions). Body content is the default property;
 * give each child its Layout attached properties as usual.
 * Purely presentational: no facade properties, so it needs no MockData
 * mirror. Consumers: LayersDrawer, ComicPagesDrawer, ComicDialogueDrawer.
 */
Popup {
    id: root

    property string title: ""
    property real uiScale: 1.0
    property bool pinned: false
    //! Figma LayersDrawer width 292 with 16dp horizontal inset each side.
    property int drawerWidth: 292
    property real compactHeightFraction: 0.6
    property int compactMaxHeight: 440
    property int tabletMaxHeight: 560

    readonly property bool isCompact: parent ? parent.width < 600 : false
    // Viewport safe margin (16) + TopBar (46) + popover gap (12).
    readonly property int topGap: AnimaTokens.spaceLg + AnimaTokens.topBarHeight + AnimaTokens.spaceMd
    readonly property int minTouch: Math.max(44, Math.round(44 * uiScale))
    readonly property int rowHeight: Math.max(56, Math.round(64 * uiScale))
    readonly property color colorSurfacePopover: AnimaTokens.popoverBg
    readonly property color colorSurfaceCard: AnimaTokens.cardBg
    readonly property color colorHairline: AnimaTokens.borderHairline
    readonly property color colorTextPrimary: AnimaTokens.textPrimary
    readonly property color colorTextSecondary: AnimaTokens.textSecondary
    readonly property color colorAccent: AnimaTokens.accentBlue
    readonly property color colorDanger: AnimaTokens.danger
    //! Accent-derived press/active tints (computed, never literal hex).
    readonly property color accentTint: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.22)
    readonly property color accentTintStrong: Qt.rgba(colorAccent.r, colorAccent.g, colorAccent.b, 0.27)

    //! Extra controls aligned right of the title (toggles, add/close buttons).
    property alias headerActions: headerRow.data
    //! Body below the header (Flickable/ListView/footer rows go here).
    default property alias content: bodyColumn.data

    modal: false
    focus: !pinned
    closePolicy: pinned ? Popup.CloseOnEscape : (Popup.CloseOnEscape | Popup.CloseOnPressOutside)
    width: isCompact ? (parent ? parent.width : 360) : drawerWidth
    height: isCompact
            ? Math.min(compactMaxHeight, parent ? parent.height * compactHeightFraction : compactMaxHeight)
            : Math.min(tabletMaxHeight, parent ? parent.height - root.topGap - AnimaTokens.spaceLg : tabletMaxHeight)
    x: isCompact ? 0 : (parent ? parent.width - width - AnimaTokens.spaceLg : 0)
    y: isCompact ? (parent ? parent.height - height : 0) : root.topGap
    // Unified popover chrome: 16dp outer padding (spaceLg).
    padding: AnimaTokens.spaceLg

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 0.94; to: 1.0; duration: AnimaTokens.motionPopoverEnterMs; easing.type: Easing.OutCubic }
        }
    }
    exit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.InCubic }
            NumberAnimation { property: "scale"; from: 1.0; to: 0.94; duration: AnimaTokens.motionPopoverExitMs; easing.type: Easing.InCubic }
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

    contentItem: ColumnLayout {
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

        // Figma "Popover Header": 18dp visual row (15dp SemiBold title left,
        // 18dp action icons right). Interactive header actions keep 44dp hit
        // boxes centered on the 18dp row.
        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: 18

            Label {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                text: root.title
                color: root.colorTextPrimary
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

            RowLayout {
                id: headerRow
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 0
            }
        }

        ColumnLayout {
            id: bodyColumn
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: AnimaTokens.spaceMd
        }
    }
}
