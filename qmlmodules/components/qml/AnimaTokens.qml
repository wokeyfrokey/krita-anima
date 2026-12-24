/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 *
 * !! GENERATED FILE - DO NOT EDIT BY HAND !!
 * Source of truth : krita-anima-figma/tokens/kis-theme-tokens.json
 * Regenerate with : python krita-anima-figma/scripts/sync-figma-tokens.py
 *
 * AnimaGlass design tokens exposed to every QML component: colors, layout
 * dimensions, corner radii, motion durations and opacity steps. Edit the
 * JSON (or export it from Figma Variables / Tokens Studio) and re-run the
 * sync script - the whole UI follows.
 */
pragma Singleton
import QtQuick

QtObject {

    // ---- color ----
    readonly property color glassBg: "#D81C1C1E"
    readonly property color popoverBg: "#F0242426"
    readonly property color cardBg: "#EB323236"
    readonly property color cardHover: "#3E3E42"
    readonly property color trackBg: "#3A3A3C"
    readonly property color borderHairline: "#1FFFFFFF"
    readonly property color borderSubtle: "#12FFFFFF"
    readonly property color innerHighlight: "#1FFFFFFF"
    readonly property color accentBlue: "#0A84FF"
    readonly property color textPrimary: "#FFFFFF"
    readonly property color textSecondary: "#ADEBEBF5"
    readonly property color handleResting: "#E5E5EA"
    readonly property color sliderFill: "#636366"
    readonly property color controlFill: "#14FFFFFF"
    readonly property color controlFillStrong: "#24FFFFFF"
    readonly property color canvasWell: "#0F0F10"
    readonly property color surfaceCanvas: "#121214"
    readonly property color scrimShadow: "#88000000"
    readonly property color glassShadow: "#52000000"
    readonly property color popoverShadow: "#73000000"
    readonly property color semanticSuccess: "#3CCB7F"
    readonly property color danger: "#F06464"

    // ---- layout ----
    readonly property int spaceXs: 4
    readonly property int spaceSm: 8
    readonly property int spaceMd: 12
    readonly property int spaceLg: 16
    readonly property int spaceXl: 24
    readonly property int topBarHeight: 46
    readonly property int topBarPaddingX: 14
    readonly property int topBarItemSpacing: 12
    readonly property int sidebarWidth: 50
    readonly property int sidebarMargin: 12
    readonly property string sidebarPosition: "left"
    readonly property int sliderCapsuleWidth: 32
    readonly property int sliderValueBarWidth: 24
    readonly property int touchTargetMin: 44
    readonly property int popoverClearance: 10
    readonly property int iconSize: 20
    readonly property int iconGrid: 24
    readonly property int shadowBlurMax: 48
    readonly property int glassShadowRadius: 24
    readonly property int glassShadowOffsetY: 8
    readonly property int popoverShadowRadius: 40
    readonly property int popoverShadowOffsetY: 16

    // ---- radius ----
    readonly property int radiusGlass: 16
    readonly property int radiusPopover: 16
    readonly property int radiusCard: 12
    readonly property int radiusButton: 10
    readonly property int radiusPill: 999

    // ---- motion ----
    readonly property int motionPopoverEnterMs: 180
    readonly property int motionPopoverExitMs: 140
    readonly property int motionSwitchMs: 160
    readonly property int motionButtonMs: 110
    readonly property real motionPressScale: 0.95
    readonly property real motionSpringStiffness: 3.2
    readonly property real motionSpringDamping: 0.32
    readonly property int motionBadgeFadeMs: 140

    // ---- opacity ----
    readonly property real opacityGlass: 0.85
    readonly property real opacityPopover: 0.94
    readonly property real opacityDisabled: 0.4

}
