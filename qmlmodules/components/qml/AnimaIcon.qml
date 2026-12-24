/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Qt.labs.folderlistmodel

/**
 * Named SVG icon slot with automatic drop-in discovery and text fallback.
 *
 * Resolution contract: a file `icons/<iconName>.svg` sitting next to this
 * component is picked up automatically (no CMake or QML edit needed in the
 * zero-compile desktop preview; packaged builds list added SVGs as resources).
 * While a file is missing, `fallbackText` renders instead, so the UI never
 * shows broken-image boxes while icons are being designed.
 *
 * Every icon is tinted dynamically via MultiEffect colorization, so Figma
 * exports may ship pure #FFFFFF monoline artwork; QML owns the color states:
 * resting AnimaTokens.textPrimary, active AnimaTokens.accentBlue, disabled AnimaTokens.textSecondary.
 */
Item {
    id: root

    //! Manifest name, e.g. "brush", "eraser", "layers" (see krita-anima-figma/mappings/icon-manifest.md).
    property string iconName: ""
    //! Optical glyph box in px (iconGrid token = 24 is the Figma export grid;
    //! rendered crisp at 75%-150% UI scale). Callers pass iconSize (20) for
    //! TopBarIconButton glyphs.
    property int size: AnimaTokens.iconGrid
    //! Dynamic tint applied to the SVG alpha (resting/active/disabled decided by the caller).
    property color color: AnimaTokens.textPrimary
    //! Text shown until icons/<iconName>.svg is dropped in.
    property string fallbackText: ""
    //! Fallback glyph font size; scale it with size in callers if needed.
    property int fallbackPixelSize: Math.max(11, Math.round(size * 0.6))
    //! Fallback glyph weight (word fallbacks read better Normal, letter glyphs DemiBold).
    property int fallbackFontWeight: Font.DemiBold

    readonly property url iconDir: Qt.resolvedUrl("icons")
    // List every SVG once and look the requested name up in memory. Re-binding
    // nameFilters on FolderListModel does not reliably re-query after the
    // first resolution, which left dynamic slots (e.g. ThumbSidebar swapping
    // undo -> prev-frame in Animation mode) stuck on their text fallback.
    readonly property bool svgAvailable: {
        if (iconName.length === 0 || svgModel.count === 0) {
            return false
        }
        var target = iconName + ".svg"
        for (var i = 0; i < svgModel.count; ++i) {
            if (svgModel.get(i, "fileName") === target) {
                return true
            }
        }
        return false
    }

    implicitWidth: svgAvailable ? size : Math.max(size, fallbackLabel.implicitWidth)
    implicitHeight: size

    // Stable full-folder listing keeps this a single cheap existence probe;
    // QFileSystemWatcher refreshes it when SVGs are dropped into icons/.
    FolderListModel {
        id: svgModel
        folder: root.iconDir
        showDirs: false
        nameFilters: ["*.svg"]
    }

    Image {
        id: svg
        anchors.centerIn: parent
        width: root.size
        height: root.size
        visible: false
        source: root.svgAvailable ? Qt.resolvedUrl("icons/" + root.iconName + ".svg") : ""
        sourceSize: Qt.size(root.size, root.size)
        fillMode: Image.PreserveAspectFit
        asynchronous: false
    }

    MultiEffect {
        anchors.fill: parent
        source: svg
        visible: root.svgAvailable && svg.status === Image.Ready
        colorization: 1.0
        colorizationColor: root.color
    }

    Label {
        id: fallbackLabel
        anchors.centerIn: parent
        visible: !root.svgAvailable
        text: root.fallbackText
        color: root.color
        font.pixelSize: root.fallbackPixelSize
        font.weight: root.fallbackFontWeight
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
