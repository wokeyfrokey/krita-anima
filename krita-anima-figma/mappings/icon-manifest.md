# Krita Anima — Icon Manifest (Figma design checklist)

Drop-in contract: export each row as a **24x24 SVG** (2 px inner safe padding →
20x20 optical artwork; monoline strokes 1.75–2 px; round caps & joins; strokes
outlined before export; flat `#FFFFFF` fill/stroke only) and save it to
`qmlmodules/components/qml/icons/<name>.svg`. The `AnimaIcon` loader picks it
up automatically in `auto-preview.bat` — the listed fallback glyph shows until
then. QML tints every icon dynamically:

| State | Color |
|---|---|
| Resting | `#F2F2F7` |
| Active / selected | `#0A84FF` |
| Disabled | `#98989D` |

## Top Bar — left cluster
| Icon name | Slot | Current fallback |
|---|---|---|
| `gallery` | Gallery button | `Gallery` / `⌂` |
| `actions` | Actions popover toggle | `Actions` / `Act` |
| `adjustments` | Adjustments popover toggle (Illustration) | `Adjust` / `Adj` |
| `select` | Selection bar toggle | `Select` / `Sel` |
| `transform` | Transform bar toggle | `Xform` / `Xfm` |
| `tool-options` | Tool options popover toggle | `Options` / `Opt` |

## Top Bar — right cluster
| Icon name | Slot | Current fallback |
|---|---|---|
| `brush` | Brush tool (Ink in Comic) | `B` / `I` |
| `smudge` | Smudge tool | `S` |
| `eraser` | Eraser tool | `E` |
| `layers` | Layers drawer toggle | `L` |
| `color-dot` | Active color swatch ring (reserved; live swatch circle renders today) | — |

## Thumb Sidebar
| Icon name | Slot | Current fallback |
|---|---|---|
| `eyedropper` | Middle button (Illustration) | `◉` |
| `undo` | Undo (Illustration) | `↶` |
| `redo` | Redo (Illustration) | `↷` |
| `flip-sidebar` | Reserved: sidebar side flip | `⇄` |

## Selection bar
| Icon name | Slot |
|---|---|
| `select-free` | Free selection |
| `select-rect` | Rectangular selection |
| `select-ellipse` | Elliptical selection |
| `select-auto` | Automatic (color-based) selection |
| `select-invert` | Invert selection |
| `select-feather` | Feather / grow-shrink |
| `copy` | Copy |
| `cut` | Cut |
| `paste` | Paste |
| `clear` | Clear |

## Transform bar
| Icon name | Slot |
|---|---|
| `xform-freeform` | Free / perspective transform |
| `xform-uniform` | Uniform scale |
| `xform-distort` | Distort |
| `xform-warp` | Warp |
| `flip-h` | Flip horizontal |
| `flip-v` | Flip vertical |
| `apply` | Apply transform |
| `cancel` | Cancel transform |

## Popovers / drawers shared chrome
| Icon name | Slot |
|---|---|
| `search` | Brush library + gallery search fields |
| `plus` | New brush / new layer / add category |
| `trash` | Delete row / remove preset |
| `duplicate` | Duplicate layer / preset |
| `lock` | Layer lock |
| `alpha-lock` | Alpha (inherit) lock |
| `eye-open` | Layer visibility on |
| `eye-closed` | Layer visibility off |
| `close` | Dismiss popover / sheet |
| `pin` | Pin popover open |
| `settings` | Options / configure entries |
| `export` | Export / share actions |

## Future v2.0.0 studio modes (reserved)
| Icon name | Slot | Current fallback |
|---|---|---|
| `mode-illustration` | Mode pill / switcher | text `Draw` |
| `mode-animation` | Mode pill / switcher | text `Anim` |
| `mode-comic` | Mode pill / switcher | text `Comic` |
| `play` | Sidebar middle button (Animation) | `▶` |
| `pause` | Sidebar middle button (Animation, playing) | `⏸` |
| `prev-frame` | Sidebar undo slot in Animation mode | `⏮` |
| `next-frame` | Sidebar redo slot in Animation mode | `⏭` |
| `onion-skin` | Onion toggle (Animation) | `Onion` / `Onn` |
| `keyframe-add` | Add blank keyframe | `+K` |
| `panel-cut` | Comic panel tool | `Panels` / `Pnl` |
| `balloon` | Comic text balloon tool | `T` |
| `colorize-mask` | Comic fill / colorize | `F` |

## Missing-core-fixes icons (Batch 14 spec — `missing-features-figma-spec.md`)
| Icon name | Slot | Planned fallback |
|---|---|---|
| `save` | Save row in Actions popover | `⇩` |
| `rotate-cw` | Rotate canvas 90° CW; CCW renders the **same SVG mirrored** (`mirror: true`) | `⟳` |
| `reset-rotation` | Reset canvas rotation | `0°` |
| `mask-add` | Add paint/filter/transform mask | `+M` |
| `inherit-alpha` | Inherit Alpha toggle (LayersDrawer) | `α↧` |
| `select-contiguous` | Contiguous selection mode chip | `⬛` |
| `exit-fullscreen` | Canvas-only recovery pill | `Exit` |
| `brush-library` | Brush preset chip (TopBar + phone) | `🖌` |

**Batch 17 dedupe notes (Figma 08-5):** two of the original ten slots were dropped —
`frame-delete` (timeline delete now renders the existing `trash` icon with `⌫`
fallback, see `AnimationTimelineDock.qml`) and `rotate-ccw` (same artwork as
`rotate-cw`, horizontally mirrored — single asset, no second export).
**Rotate vs undo/redo semantics:** `rotate-cw`/`rotate-ccw` are canvas-viewport
transform actions, kept **distinct** from `undo`/`redo` (edit-history ops —
`↶`/`↷`, rows above). Rotate uses a full-circle arrow (`⟳`) mirrored for CCW, so
no `undo`/`redo` artwork is reused or aliased; the two pairs stay separate icons.
Author **8** SVGs for this section, not 10.
