/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * AnimaGlass / PopoverCard — elevated glass popup wrapper: deep charcoal
 * translucent surface (popoverBg token), continuous 16dp corners, 1px specular
 * rim, soft ambient shadow. Enter springs the card open from the top caret:
 * opacity + background scale 0.94 -> 1.0 (OutQuint, motionPopoverEnterMs),
 * anchored via transformOrigin: Item.Top; exit collapses (InCubic,
 * motionPopoverExitMs). Optional upward triangular caret aligned to the
 * triggering toolbar icon. Use as the ROOT type of transient popovers; add
 * content to contentItem / children as with Popup.
 */
Popup {
    id: card

    property real cornerRadius: AnimaTokens.radiusPopover
    property color surfaceColor: AnimaTokens.popoverBg
    //! Caret points up toward the trigger button.
    property bool showCaret: false
    //! Caret center, in popup-local coordinates (caller binds trigger-x).
    property real caretX: width / 2
    //! Enter duration; callers may override, exit uses the dedicated token.
    property int animDuration: AnimaTokens.motionPopoverEnterMs
    property int exitAnimDuration: AnimaTokens.motionPopoverExitMs

    // Unified 4/8pt popover chrome: 16dp outer padding (spaceLg).
    padding: AnimaTokens.spaceLg
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0;
                              duration: card.animDuration; easing.type: Easing.OutQuint }
            NumberAnimation { target: bgHost; property: "scale"; from: 0.94; to: 1.0;
                              duration: card.animDuration; easing.type: Easing.OutQuint }
        }
    }
    exit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 1.0; to: 0.0;
                              duration: card.exitAnimDuration; easing.type: Easing.InCubic }
            NumberAnimation { target: bgHost; property: "scale"; from: 1.0; to: 0.94;
                              duration: card.exitAnimDuration; easing.type: Easing.InCubic }
        }
    }

    background: Item {
        id: bgHost
        //! Collapse toward the top caret instead of the card center.
        transformOrigin: Item.Top

        // Figma "Glass / Popover & Drawer": blur 32 + shadow #00000073
        // offset (0,16) radius 40 — wired through the popover shadow tokens.
        GlassSurface {
            anchors.fill: parent
            cornerRadius: card.cornerRadius
            surfaceColor: card.surfaceColor
            shadowColor: AnimaTokens.popoverShadow
            shadowRadius: AnimaTokens.popoverShadowRadius
            shadowOffsetY: AnimaTokens.popoverShadowOffsetY
        }

        // Upward caret: a rotated square half-sunk into the top edge, painted
        // over the rim so it merges with the surface like a real callout.
        Rectangle {
            id: caret
            visible: card.showCaret
            width: 15
            height: 15
            radius: 3
            rotation: 45
            readonly property real cx: Math.max(20, Math.min(card.width - 20, card.caretX))
            x: cx - width / 2
            y: -height / 2 + 3
            color: card.surfaceColor
        }
    }
}
