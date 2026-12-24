# UI Handoff — QML + AnimaGlass + Figma token refactor

Date: 2026-12-24. This file supersedes `UI_HANDOFF_DEEPSEEK.md` for all future
UI-redesign sessions. `AGENTS.md` remains the binding operating contract; this
handoff records the current baseline, available references, and the exact loop
for the next agent.

## 1. Current baseline

| Item | State |
|---|---|
| Working branch | `fix/engine-build-blockers` |
| Starting HEAD for this pass | `51d753573e` — `style(ui): align contextual bars, docks, and adaptive layouts with Figma` |
| Static gates | `check-all.cmd` reports G1–G4 all pass (`0` errors / `0` warnings) |
| Figma source | `Krita-Anima-—-UI-Draft`, fileKey `xAiIHOCdzNChD6awdwaDH4` |
| Qt preview runtime | `C:\Qt\6.8.0\msvc2022_64\bin\qml.exe`; use `-style Basic` |
| Python used for gates | `C:\Python314\python.exe` |
| Local capture directory | `krita-anima-figma/preview/_ui_shots/` (now Git-ignored) |

Do not treat static gate success as visual parity. The next agent must inspect
both the Figma screenshot and the local Qt render before declaring a component
correct.

## 2. Explicit multimodal / screenshot permissions

The old text-only restriction is obsolete. The active permissions are:

- `figma.get_metadata`
- `figma.get_variable_defs`
- `figma.get_design_context`
- `figma.get_screenshot`
- local Qt 6.8 preview rendering and `grabToImage` screenshots

Call `figma.create_session({ fileKey, description })` once for a Figma file
session and pass its returned `sessionId` to eligible file tools.

Scope `get_design_context` and `get_screenshot` to one small component or
sub-frame node ID at a time. If a call times out or overflows, call
`get_metadata` one level deeper and retry the smaller child. Do not fall back to
metadata-only guessing and do not loop on the same oversized node.

## 3. Allowed and forbidden write scope

Allowed UI-redesign scope:

- `qmlmodules/components/qml/` and its `icons/` directory
- `qmlmodules/components/CMakeLists.txt`, only inside the existing
  `if (QT_MAJOR_VERSION STREQUAL "6")` block, when files are added/renamed
- `krita-anima-figma/tokens/kis-theme-tokens.json`, followed by regeneration
- `krita-anima-figma/mappings/`
- `krita-anima-figma/preview/MockData.qml` and `MockLauncher.qml`
- UI handoff / mapping docs when they record verified facts

Forbidden unless the user explicitly expands scope:

- `libs/`, `plugins/`, `krita/`, `packaging/`
- `qmlmodules/components/*.h`, `qmlmodules/components/*.cpp`
- `krita-anima-figma/figma-mcp-config.json`
- real `figd_` tokens, API keys, secrets, or environment values
- `sunny-squid` worktree
- `test.tif`, temporary capture files, and any artifact under `_ui_shots/`

## 4. Preserve the public runtime contract

Refactoring may change layout, sizing, transitions, visual properties, and
internal primitives, but must preserve:

- every existing QML `property`, `signal`, and `Q_INVOKABLE` consumer name
- `Kis*Facade` / `Kis*Model` method names and the `attachView` compatibility path
- drawer mutual exclusion among `LayersDrawer`, `ComicPagesDrawer`, and
  `ComicDialogueDrawer`
- `MockData.qml` facade mirrors in lockstep with QML
- zero hardcoded canonical/unlisted hex in QML outside generated `AnimaTokens.qml`
- no raw unstyled `Button`, `Slider`, or `Switch` controls
- at least `44dp` interactive hit targets even at `uiScale = 0.75`
- zero clipping at `uiScale = 1.5`

`AnimaTokens.qml` and `qmldir` are generated artifacts. Edit only:

```powershell
C:\Python314\python.exe krita-anima-figma\scripts\sync-figma-tokens.py
```

Then run the verification gates from the repo root:

```powershell
krita-anima-figma\scripts\check-all.cmd
```

For the individual G3 boundary check, use Git Bash explicitly:

```powershell
& "C:\Program Files\Git\bin\bash.exe" krita-anima-figma/scripts/upstream-check.sh
```

## 5. Figma node map for the 02_Tablet workspace

Page: `1:3` — `02_Tablet_1180x820`.

Root frame: `1:277` — `Tablet_1180x820_Workspace`, 1180 × 820.

| Component | Figma node | Current QML entry point |
|---|---|---|
| TopBar | `1:283` | `qmlmodules/components/qml/TopBar.qml` |
| ThumbSidebar | `1:344` | `qmlmodules/components/qml/ThumbSidebar.qml` |
| BrushLibraryPopover | `1:366` | `qmlmodules/components/qml/BrushLibraryPopover.qml` |
| LayersDrawer | `1:406` | `qmlmodules/components/qml/LayersDrawer.qml` |
| ActionsPopover | `1:469` | `qmlmodules/components/qml/ActionsPopover.qml` |
| ColorStudioPopover | `1:500` | `qmlmodules/components/qml/ColorStudioPopover.qml` |

Use `get_metadata(1:3)` or `get_metadata(1:277)` before each slice to discover
current child node IDs. Do not rely on this table alone if the Figma file has
changed.

## 6. What is already in the uncommitted UI pass

The pending baseline contains a broad Figma-alignment refactor across:

- tokens: `spaceXs`, `spaceSm`, `spaceMd`, `spaceLg`, `spaceXl` added to
  `kis-theme-tokens.json`, `AnimaTokens.qml`, and all token consumers
- chrome primitives: `GlassSurface`, `CapsuleSlider`, `IosSwitch`, `PopoverCard`
- main shell: `AnimaCanvasShell`, `TopBar`, `ThumbSidebar`, `GalleryScreen`
- contextual controls: `ActionsPopover`, `AdjustmentsPopover`,
  `BrushLibraryPopover`, `ColorStudioPopover`, `PerspectivePopover`,
  `SelectionBar`, `ToolOptionsPopover`, `TransformBar`
- shared shells: `DrawerShell`, `ComicModePill`
- icons: 30 new SVG files in `qmlmodules/components/qml/icons/`;
  `AnimaIcon.qml` now lists the folder once and resolves exact filenames without
  the old dynamic `FolderListModel.nameFilters` refresh bug

The current visual claim is “structurally aligned and static-gated,” not final
Figma parity. The next agent should inspect locally retained before/after PNGs,
then rerun visual diffs against the live Figma screenshots.

## 7. Recommended first session loop

1. Read `AGENTS.md` and this file.
2. Confirm `git status --short` and `git rev-parse --short HEAD`.
3. Run `krita-anima-figma\scripts\check-all.cmd` before editing.
4. Open a Figma session for `xAiIHOCdzNChD6awdwaDH4`.
5. Start with one slice only: `TopBar` + `ThumbSidebar`.
6. Pull small-node metadata, design context, and screenshots one node at a time.
7. Capture the current local render:
   - viewports: `390×844`, `600×800`, `1180×820`, `1536×864`
   - launcher: `krita-anima-figma/preview/MockLauncher.qml`
   - required env: `QT_QUICK_CONTROLS_STYLE=Basic`
   - if headless frames are blank, retry with `QT_QUICK_BACKEND=software`;
     if offscreen still produces empty output, use one brief live window capture
8. Produce a visual gap list before editing. Record node ID, gap type, chosen
   fix, and remaining gap.
9. Edit QML / token JSON / mappings only within the allowed scope.
10. Regenerate tokens and rerun all gates.
11. Capture an after screenshot and compare it directly to the Figma PNG.
12. Stop after the approved slice and request visual sign-off before expanding
    to other components.

## 8. Ready-to-paste Antigravity kickoff

```text
TASK: Refactor krita-anima QML + AnimaGlass primitives + design tokens to match
Figma file xAiIHOCdzNChD6awdwaDH4. Read specs-krita-anima/UI_HANDOFF_NEXT_AGENT.md
and AGENTS.md first. Multimodal Figma tools and local Qt screenshot inspection
are allowed.

FIRST SLICE: TopBar + ThumbSidebar.
Do not start editing until you have:
1. a Figma node screenshot/design-context reference for each target,
2. a local Qt before screenshot at 1180×820,
3. a visual gap list with node IDs and fix classification.

Apply structural QML refactoring where needed, but preserve all public
properties/signals/facade APIs and drawer mutual exclusion. Edit only
kis-theme-tokens.json for token changes; regenerate AnimaTokens.qml and qmldir.
After edits, run sync-figma-tokens.py and all four gates, capture the after
screenshot, and stop for user visual sign-off. Do not commit or push until the
user approves the after PNG.
```

## 9. Verification required before any commit

The commit author must paste, verbatim:

- gate output from `check-all.cmd`
- exact changed-file list from `git status --short`
- `git diff --stat`
- a visual diff table showing at least one Figma screenshot vs one local
  `_after.png` comparison
- confirmation that no temporary PNGs, `test.tif`, secrets, or real Figma tokens
  are staged
