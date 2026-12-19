# 08_Missing_Core_Fixes — Figma Blueprint & Wiring Spec

> Source: End-to-End Reachability Audit (Engram #576). This file is the
> copy-paste build guide for a new **Figma page** in `Krita-Anima-—-UI-Draft`
> (`xAiIHOCdzNChD6awdwaDH4`) plus the exact QML/MockData/facade contract names
> for Batch 15. The Figma MCP session is read-only, so the page is created
> manually from this hierarchy. **Every color/radius/duration below is an
> existing `kis-theme-tokens.json` name — no new tokens, no hardcoded hex.**

## Page setup (Figma)

- Create page **`08_Missing_Core_Fixes`** (after `07_Brand_Motion`).
- Frame styles reused from other pages: dark canvas background
  `layout.color.surfaceCanvas` frame fill, sections laid out as
  `240px-gap` horizontal rows of component frames with a section title
  (`typography.labelLarge`, `color.textPrimary`).
- All interactive nodes: auto-layout, min hit rect **44×44**
  (`layout.touchTargetMin`) even inside `uiScale = 0.75` variants
  (spec the 0.75 size in a note layer, not a token).

### Section A — Brush Library Trigger (kills the popover dead end)

| Node (layer name) | Size | Fill / stroke | Contents |
|---|---|---|---|
| `A/TopBar BrushChip` | h = `layout.topBarHeight`, pill w ≥ 96 | `color.cardBg`, border 1px `color.borderHairline`, radius `radius.pill` | `AnimaIcon brush-library` 24 + preset-name Label `typography.labelMedium` `color.textPrimary` + chevron `▾` `color.textSecondary` |
| `A/TopBar BrushChip · Active` | same | border 1px `color.accentBlue`, fill `color.cardHover` | same, icon tint `color.accentBlue` |
| `A/Phone BrushChip` | h ≥ 44, w = fill | same as TopBar chip, compact (icon + truncated name) | replaces text label below 360dp |

Interaction spec (Batch 15): tap → `brushModel.popoverOpen = true`
(`BrushLibraryPopover.qml:36` already binds visibility to it).

### Section B — Save Action

| Node | Size | Style | Notes |
|---|---|---|---|
| `B/ActionsRow Save` | h ≥ 44, w = popover width − 2·`layout.popoverClearance` | Row: `AnimaIcon save` + Label "Save" (`color.textPrimary`), hover/fill `color.cardHover`, radius `radius.button` | ActionsPopover Canvas tab, directly above Crop/Resize row |
| `B/ActionsRow Export KRA` (existing) | — | — | unchanged; Save sits visually above the export group |
| `B/Toast Saved` | h = `radius`-rounded pill | `color.glassBg` + border `color.borderHairline`, text `color.semanticSuccess` | confirms `saveRequested` round-trip |

Contract: `KisActionsFacade.saveDocument()` + `sigSaveDocument()`;
`Ctrl+S` in `DesktopShortcuts.qml`; null-safe like `requestCropResize`.

### Section C — Phone Parity Controls (390×844)

| Node | Size | Contents |
|---|---|---|
| `C/PhoneUndoRedoPair` | each button 44×44, gap 6 | `AnimaIcon undo` / `redo`, resting `color.textPrimary`, disabled `opacity.disabled` + `color.textSecondary` |
| `C/PhoneBrushQuickPill` | h ≥ 44, w ≥ 72 | icon `brush-library` + current size px text; tap opens mini-drawer |
| `C/PhoneBrushMiniDrawer` | sheet w = 342, h = 96, radius `radius.card`, fill `color.popoverBg`, border `color.borderHairline` | two `CapsuleSlider`s: Size + Opacity, labels `color.textSecondary`; bind to `brushSize` / `brushOpacity` |
| `C/PhoneSelXformChips` | h ≥ 44 each | existing `select` / `transform` icons + labels; placed in Actions popover "Canvas" group; active state border `color.accentBlue` |

Placement: Undo/Redo pair + BrushQuickPill join `PhoneBottomBar` left cluster;
layers/color buttons shift right. All ≥ 44dp at uiScale 0.75 (44 is floor,
scale-up only).

### Section D — Canvas-Only Recovery Pill

| Node | Size | Style |
|---|---|---|
| `D/ExitFullscreenPill` | h ≥ 44, w = text + 32 | `color.glassBg` @ `opacity.glass`, border `color.borderHairline`, radius `radius.pill`, icon `exit-fullscreen` + "Exit" `color.textPrimary` |

Behavior: only visible when `topBarFacade.canvasOnly === true`; bottom-center,
margin 12; fade per `motion.popoverEnterMs` / `motion.popoverExitMs`.
Guarantees touch users can never be trapped chrome-less.

### Section E — Masks & Inherit Alpha (LayersDrawer)

| Node | Size | Contents |
|---|---|---|
| `E/AddMaskMenu` | rows h ≥ 44, menu radius `radius.card`, fill `color.cardBg` | `MenuItems`: Paint Mask (`mask-add`), Filter Mask (`mask-add`), Transform Mask (`mask-add`) |
| `E/LayerRow MaskBadge` | 20×20 inside 48px row left slot | mini mask glyph, tint `color.handleResting`; active `color.textPrimary` |
| `E/InheritAlphaToggle` | next to existing `α Lock`, 44×44 | text `α↧`; on = border `color.accentBlue` + fill `color.cardHover`; off = `color.borderHairline` |

Contracts: extend `KisLayersDrawerModel.addLayer(type)` vocabulary with
`"paint_mask" | "filter_mask" | "transform_mask"` (attached to selected row);
new `Q_INVOKABLE void toggleInheritAlpha(int row)` + role `inheritAlpha`.

### Section F — Timeline Delete Frame

| Node | Size | Style |
|---|---|---|
| `F/FrameDeleteButton` | 44×44, beside Dup | icon `frame-delete`, resting `color.textPrimary`; **disabled** when `frameCount === 1`: `opacity.disabled` + `color.textSecondary` |

Contract: `KisAnimationTimelineFacade.deleteCurrentFrame()` (+ mock mirror).

### Section G — Rotate Canvas & Contiguous Selection

| Node | Size | Contents |
|---|---|---|
| `G/RotateRow` | two 44×44 buttons, gap 8 | `rotate-ccw` (−90°) / `rotate-cw` (+90°), labels `color.textSecondary`; plus existing-style `G/ResetRotation` action row using `reset-rotation` |
| `G/SelectChip Contiguous` | same size as existing `Free/Rect/Ellipse/Auto` chips | icon `select-contiguous`; active state = border `color.accentBlue`, fill `color.cardHover` |

Contract: `KisActionsFacade.rotateCanvas(int degrees)` (`-90 | 90 | 0`);
`selectMode("contiguous")` already string-generic in
`KisSelectionBarFacade.h:36` — chip list is the only change.

### Section H — 09_Future_v2_Roadmap (spec page placeholder, do NOT build)

Add a page **`09_Future_v2_Roadmap`** containing only title frames + this list
(no components yet):

1. `ComicPagesDrawer` — multi-page comic manager (page grid, reorder, per-page
   onion).
2. `ComicDialogueDrawer` — all-pages dialogue/script manager.
3. `FilterPickerSheet` — generic filter browser (closes the "remaining Krita
   filters" gap; supersede the fixed 8-item adjustments list or bridge to the
   desktop filter docker).
4. Metadata editor sheet (XMP: title/author/rights) beyond read-only canvas
   info.
5. Reference-image management surface (add/move/scale, today visibility-only).

## Icon slots required (added to `icon-manifest.md`)

`save`, `rotate-cw`, `rotate-ccw`, `reset-rotation`, `mask-add`,
`inherit-alpha`, `select-contiguous`, `frame-delete`, `exit-fullscreen`,
`brush-library` — all 24×24 SVG per the drop-in contract (flat `#FFFFFF`,
1.75–2px monoline). Fallback glyphs are defined in Batch 15 QML so preview
works before SVG export.

> **Batch 17 dedupe amendment (supersedes the list above for asset counts):**
> `frame-delete` was dropped — the timeline delete button renders the existing
> `trash` icon (`⌫` fallback); `rotate-ccw` was dropped — it reuses the
> `rotate-cw` asset mirrored. Author **8** SVGs, not 10. See
> `icon-manifest.md` § Missing-core-fixes icons.

## Token & gate compliance

- Zero new tokens: all bindings resolve inside the existing 48-property
  `AnimaTokens.qml` (G1 unaffected).
- Batch 15 must keep G2 at 0/0 (token-bound colors only), G3 (Qt 6 gating —
  facade edits stay in existing files, no CMake changes), G4 (every new
  facade property mirrored in `MockData.qml` verbatim by name).
