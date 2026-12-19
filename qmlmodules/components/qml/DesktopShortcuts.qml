/*
 * SPDX-License-Identifier: GPL-3.0-or-later
 */
import QtQuick

/**
 * Reusable desktop keyboard shortcuts controller for krita-anima (v2.1.0-desktop-parity).
 * Mounted inside AnimaCanvasShell and works in both the compiled Qt 6 host and qml6 preview.
 */
Item {
    id: root

    property var topBarFacade: null
    property var thumbSidebarFacade: null
    property var studioModeFacade: null
    property var timelineFacade: null
    property var actionsFacade: null
    property bool shortcutsEnabled: true

    visible: false
    enabled: shortcutsEnabled

    // Undo / Redo
    Shortcut {
        sequences: [StandardKey.Undo, "Ctrl+Z"]
        enabled: root.shortcutsEnabled
        context: Qt.ApplicationShortcut
        onActivated: if (root.thumbSidebarFacade) root.thumbSidebarFacade.undo()
    }
    Shortcut {
        sequences: [StandardKey.Redo, "Ctrl+Shift+Z", "Ctrl+Y"]
        enabled: root.shortcutsEnabled
        context: Qt.ApplicationShortcut
        onActivated: if (root.thumbSidebarFacade) root.thumbSidebarFacade.redo()
    }

    // Primary drawing tools
    Shortcut {
        sequence: "B"
        enabled: root.shortcutsEnabled
        context: Qt.ApplicationShortcut
        onActivated: if (root.topBarFacade) root.topBarFacade.activateTool("brush")
    }
    Shortcut {
        sequence: "S"
        enabled: root.shortcutsEnabled
        context: Qt.ApplicationShortcut
        onActivated: if (root.topBarFacade) root.topBarFacade.activateTool("smudge")
    }
    Shortcut {
        sequence: "E"
        enabled: root.shortcutsEnabled
        context: Qt.ApplicationShortcut
        onActivated: if (root.topBarFacade) root.topBarFacade.activateTool("eraser")
    }

    // Save document
    Shortcut {
        sequence: "Ctrl+S"
        enabled: root.shortcutsEnabled && root.actionsFacade !== null
        context: Qt.ApplicationShortcut
        onActivated: if (root.actionsFacade) root.actionsFacade.saveDocument()
    }

    // Selection / Transform toggles
    Shortcut {
        sequence: "V"
        enabled: root.shortcutsEnabled
        context: Qt.ApplicationShortcut
        onActivated: if (root.topBarFacade) root.topBarFacade.toggleSelection()
    }
    Shortcut {
        sequence: "Ctrl+T"
        enabled: root.shortcutsEnabled
        context: Qt.ApplicationShortcut
        onActivated: if (root.topBarFacade) root.topBarFacade.toggleTransform()
    }

    // Brush size step
    Shortcut {
        sequence: "["
        enabled: root.shortcutsEnabled
        context: Qt.ApplicationShortcut
        onActivated: {
            if (root.thumbSidebarFacade) {
                root.thumbSidebarFacade.brushSize = Math.max(1, root.thumbSidebarFacade.brushSize - 4)
            }
        }
    }
    Shortcut {
        sequence: "]"
        enabled: root.shortcutsEnabled
        context: Qt.ApplicationShortcut
        onActivated: {
            if (root.thumbSidebarFacade) {
                root.thumbSidebarFacade.brushSize = Math.min(500, root.thumbSidebarFacade.brushSize + 4)
            }
        }
    }

    // Canvas-only / fullscreen toggle
    Shortcut {
        sequence: "Tab"
        enabled: root.shortcutsEnabled
        context: Qt.ApplicationShortcut
        onActivated: {
            if (root.topBarFacade) {
                root.topBarFacade.canvasOnly = !root.topBarFacade.canvasOnly
            }
        }
    }

    // 3-Mode Studio switching (1 = Illustration, 2 = Animation, 3 = Comic)
    Shortcut {
        sequence: "1"
        enabled: root.shortcutsEnabled && root.studioModeFacade && root.studioModeFacade.v2ModesEnabled
        context: Qt.ApplicationShortcut
        onActivated: if (root.studioModeFacade) root.studioModeFacade.activeMode = 0
    }
    Shortcut {
        sequence: "2"
        enabled: root.shortcutsEnabled && root.studioModeFacade && root.studioModeFacade.v2ModesEnabled
        context: Qt.ApplicationShortcut
        onActivated: if (root.studioModeFacade) root.studioModeFacade.activeMode = 1
    }
    Shortcut {
        sequence: "3"
        enabled: root.shortcutsEnabled && root.studioModeFacade && root.studioModeFacade.v2ModesEnabled
        context: Qt.ApplicationShortcut
        onActivated: if (root.studioModeFacade) root.studioModeFacade.activeMode = 2
    }

    // Play/Pause timeline in Animation Mode
    Shortcut {
        sequence: "Space"
        enabled: root.shortcutsEnabled && root.studioModeFacade && root.studioModeFacade.activeMode === 1
        context: Qt.ApplicationShortcut
        onActivated: if (root.timelineFacade) root.timelineFacade.togglePlay()
    }
}
