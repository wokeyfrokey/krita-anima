# `krita-anima` Zero-Compile Desktop QML Preview (`v2.0.0-alpha.4-preview`)

Launch and interactively test the real Qt 6 QML views (`qmlmodules/components/qml/*.qml`) with **zero C++ compilation**, **zero Android SDK/NDK**, and **zero emulator**.

---

## Launch Command

Windows (recommended, one click):

```bat
krita-anima-figma\preview\auto-preview.bat
```

Auto-installs `aqtinstall` + Qt 6.8.0 (`win64_msvc2022_64`) into `C:\Qt` on first run if
missing, then launches the preview. Use the passive `krita-anima-figma\preview\launch-preview.bat`
instead if Qt 6 is already installed (it never downloads anything).

macOS / Linux:

```bash
bash krita-anima-figma/preview/launch-preview.sh
```

Or directly:

```bash
qml -style Basic -I krita-anima-figma/preview krita-anima-figma/preview/MockLauncher.qml
```

---

## Debug Strip Controls

- **Viewports:** `Phone (390×844)` · `Narrow Tablet (600×800)` · `Tablet (1180×820)` · `Desktop (1536×864)`
- **UI Scale:** `75%` · `100%` · `125%` · `150%` (synced live with `MockData.actionsFacade.uiScale`)
- **Studio Modes:** `Illustration` · `Animation` · `Comic`
- **Canvas Background:** `Checker` · `Paper` · `Grid` (evaluate frosted chrome & `ColorDropOverlay`)
- **Overlays:** `Gallery` · `Canvas Shell` · `Setup Wizard` · `Selection Bar` · `Transform Bar` · `Adjustments` · `Tool Options` · `Quick Menu` · `Loupe` · `Color-Drop` · `Toast` · `Flip Sidebar`

---

## Visual QA Checklist

- [ ] **Phone (`390×844`) at `0.75x`, `1.0x`, `1.5x`:** Confirm `phoneTopMicroBar` (`Gallery`, `Mode Pill`, `Opts`, `Actions`) and `PhoneBottomBar` fit without clipping; `Adjustments` bottom bar splits cleanly across two rows and stays above bottom docks.
- [ ] **Narrow Tablet (`600×800`) at `0.75x`, `1.0x`, `1.5x`:** Confirm `TopBar` left cluster scrolls inside its `Flickable` without overlapping the right cluster and dynamic height prevents clipping at `1.5x`.
- [ ] **Tablet (`1180×820`) & Desktop (`1536×864`) at `0.75x`, `1.0x`, `1.5x`:** Verify `ColorDropOverlay` and `StatusToast` clear the scaled `TopBar`, and detached `miniPalette` clears active bottom docks.
- [ ] **3-Mode Studio:**
  - `Illustration`: `TopBar` (`Adjust`), `ThumbSidebar` (`Eyedropper`, `Undo/Redo`).
  - `Animation`: `AnimationTimelineDock`, `ThumbSidebar` transport swap (`Play/Pause`, `Prev/Next`), Onion Skin popover closes when leaving Animation mode, `Dup` preserves frame metadata.
  - `Comic`: `ComicModePill`, `T` (`Balloon`) and `Panels` active highlights, `F` (`Fill/Colorize`) action styling.
- [ ] **Popovers & Auto-Dismiss:** Verify `enter:`/`exit:` transitions on `GalleryScreen` `presetPopup`, `LayersDrawer`, `BrushLibraryPopover`, `ColorStudioPopover`, `ActionsPopover`, `AdjustmentsPopover`, and `ToolOptionsPopover`.
- [ ] **Canvas Background Contrast:** Switch between `Checker`, `Paper`, and `Grid` to verify frosted chrome readability and `ColorDropOverlay` legibility.
