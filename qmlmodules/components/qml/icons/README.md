# AnimaIcon drop-in slots

Every file placed here named exactly like a manifest entry is picked up by
`../AnimaIcon.qml` with **zero QML or CMake edits** in the desktop preview
(double-click `krita-anima-figma/preview/auto-preview.bat`):

1. Export the icon from Figma as **SVG**, 24x24 frame (2 px inner safe padding,
   1.75-2 px monoline strokes, round caps/joins, outlined strokes).
2. Save it here as `<icon-name>.svg` (e.g. `brush.svg`, `eraser.svg`,
   `layers.svg`).
3. The matching button switches from its fallback letter/word to the vector
   glyph instantly. Colors are owned by QML (`MultiEffect` tinting), so ship
   pure `#FFFFFF` flat artwork; it will render `AnimaTokens.textPrimary`
   resting, `AnimaTokens.accentBlue` active and `AnimaTokens.textSecondary`
   disabled automatically (token values, never hardcoded in QML).

Full required filename checklist:
`krita-anima-figma/mappings/icon-manifest.md`

Figma export contract and env setup:
`krita-anima-figma/FIGMA_MCP_SETUP.md`

Packaged (non-preview) note: the QML loader needs no changes, but new SVG
files must be added to the app's resource list at the next release packaging
pass so they ship inside the binary.
