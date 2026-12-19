/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick

/**
 * AnimaGlass / FloatingSurface — shared pill-shaped frosted-glass surface for
 * floating chrome (Batch 17; mirrors Figma 01_Components/FloatingSurface,
 * node 20:16: topbar-glass fill + hairline rim + full pill radius).
 * Consumers: StatusToast, the canvas-only Exit pill background, and the phone
 * brush mini-sheet popup (which overrides surfaceColor to the popover glass).
 * Purely presentational: zero facade properties, no MockData mirror.
 */
Rectangle {
    id: root
    property color surfaceColor: AnimaTokens.glassBg
    property color rimColor: AnimaTokens.borderHairline

    radius: height / 2
    color: surfaceColor
    border.width: 1
    border.color: rimColor
}
