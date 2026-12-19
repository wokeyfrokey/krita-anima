/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls

/**
 * AnimaGlass / PopoverCard — elevated glass popup wrapper: deep charcoal
 * translucent surface (#F0242426), continuous 16dp corners, 1px specular rim,
 * soft ambient shadow, and 160ms OutCubic opacity+scale (0.94 -> 1.0)
 * enter/exit transitions. Optional upward triangular caret aligned to the
 * triggering toolbar icon. Use as the ROOT type of transient popovers; add
 * content to contentItem / children as with Popup.
 */
Popup {
    id: card

    property real cornerRadius: 16
    property color surfaceColor: "#F0242426"
    //! Caret points up toward the trigger button.
    property bool showCaret: false
    //! Caret center, in popup-local coordinates (caller binds trigger-x).
    property real caretX: width / 2
    property int animDuration: 160

    padding: 14
    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            contentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             contentHeight + topPadding + bottomPadding)

    enter: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0;
                              duration: card.animDuration; easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 0.94; to: 1.0;
                              duration: card.animDuration; easing.type: Easing.OutCubic }
        }
    }
    exit: Transition {
        ParallelAnimation {
            NumberAnimation { property: "opacity"; from: 1.0; to: 0.0;
                              duration: Math.round(card.animDuration * 0.8); easing.type: Easing.OutCubic }
            NumberAnimation { property: "scale"; from: 1.0; to: 0.94;
                              duration: Math.round(card.animDuration * 0.8); easing.type: Easing.OutCubic }
        }
    }

    background: Item {
        GlassSurface {
            anchors.fill: parent
            cornerRadius: card.cornerRadius
            surfaceColor: card.surfaceColor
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
