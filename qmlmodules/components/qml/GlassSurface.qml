/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Effects

/**
 * AnimaGlass / GlassSurface — the frosted-acrylic base every elevated surface
 * builds on. Translucent fill, one clean 1px specular outer rim, a borderless
 * top-lit frosted sheen gradient clipped to the panel radius, and a soft
 * ambient shadow via Qt6 MultiEffect (which paints the hidden source panel
 * plus a blurred copy behind it).
 *
 * Drop-in for a plain `background: Rectangle { ... }`. Falls back to a direct
 * (un-shadowed) Rectangle if the effect cannot render.
 */
Item {
    id: surface

    //! Canonical spec property. `radius` is kept as an ergonomic alias so
    //! call-sites can use whichever reads better.
    property real cornerRadius: 16
    property alias radius: surface.cornerRadius
    property color surfaceColor: AnimaTokens.glassBg
    property bool showShadow: true
    property bool showRim: true
    property bool showHighlight: true
    property color hairlineColor: AnimaTokens.borderHairline
    //! Figma chrome elevation: DROP_SHADOW #00000052, offset (0,8), radius 24.
    //! Popovers/drawers override these with the popover shadow tokens.
    property color shadowColor: AnimaTokens.glassShadow
    property real shadowRadius: AnimaTokens.glassShadowRadius
    property real shadowOffsetY: AnimaTokens.glassShadowOffsetY

    implicitWidth: 100
    implicitHeight: 100

    MultiEffect {
        anchors.fill: parent
        visible: surface.showShadow
        source: panel
        shadowEnabled: true
        shadowColor: surface.shadowColor
        blurMax: AnimaTokens.shadowBlurMax
        shadowBlur: Math.min(1.0, surface.shadowRadius / AnimaTokens.shadowBlurMax)
        shadowVerticalOffset: surface.shadowOffsetY
        shadowHorizontalOffset: 0
    }

    Rectangle {
        id: panel
        anchors.fill: parent
        // When shadowed, MultiEffect paints this hidden source; otherwise it
        // draws itself directly.
        visible: !surface.showShadow
        radius: surface.cornerRadius
        color: surface.surfaceColor
        border.width: surface.showRim ? 1 : 0
        border.color: surface.hairlineColor

        // Top-lit glass sheen: borderless vertical gradient on a rectangle
        // sharing the panel's exact radius. Qt clips the gradient to that
        // rounded shape, so there is no overhanging 1px line and no inner
        // bubble outline cutting across child controls.
        Rectangle {
            visible: surface.showHighlight
            anchors.fill: parent
            radius: parent.radius
            color: "transparent"
            border.width: 0
            gradient: Gradient {
                GradientStop { position: 0.0; color: AnimaTokens.innerHighlight }
                GradientStop { position: 0.22; color: "transparent" }
            }
        }
    }
}
