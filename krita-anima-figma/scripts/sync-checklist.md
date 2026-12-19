# Figma MCP Sync Checklist (`krita-anima`)

Run this deterministic checklist every time a frame or component is pulled from Figma via MCP:

1. **Read Frame Metadata & Tokens**
   - Query the target page/frame using the naming convention in [`../README.md`](../README.md) (`00_Tokens` through `05_Power_Features`).
   - Capture dimensions, padding, radii, typography, and colors.

2. **Validate Against `kis-theme-tokens.json`**
   - Compare every pulled color, radius, spacing value, and font size against [`../tokens/kis-theme-tokens.json`](../tokens/kis-theme-tokens.json).
   - Flag any **off-token colors**, arbitrary spacing values, or **interactive touch targets smaller than `44dp`**.

3. **Reuse Existing `org.krita.components` Controls First**
   - Check [`../mappings/component-map.md`](../mappings/component-map.md) and `qmlmodules/components/qml/` before creating any new QML primitive.
   - Bind to `KisTheme` tokens rather than hardcoding hex colors or pixel widths.

4. **Verify Both Responsive Breakpoints**
   - Confirm **Tablet Mode (Expanded, `>= 600dp`)** layout (floating top bar, flippable edge thumb sidebar, anchored popovers).
   - Confirm **Phone Mode (Compact, `< 600dp`)** layout (bottom thumb toolbar, swipe-down bottom sheets).
   - Confirm safe-area / cutout insets and left/right sidebar flip behavior.

5. **Static & Hygiene Checks**
   - Confirm zero hardcoded secret tokens (`figd_`) were introduced anywhere in the repo.
   - Confirm zero legacy `.ui` / `QtWidgets` files were generated or modified for new mobile views.
   - Confirm zero hardcoded pixel-hack scaling or `QPlatformScreen::densityAdjustment` dependencies.
   - Confirm zero commercial competitor app names appear in filenames, comments, JSON keys, or commit messages.
   - Update [`../../specs-krita-anima/MILESTONES.md`](../../specs-krita-anima/MILESTONES.md) if the synced component completes a tracked task.
