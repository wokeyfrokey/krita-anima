# `krita-anima` Zero-Compile Desktop QML Preview (`v1.7.0`)

Launch and interactively test the real Qt 6 QML views (`qmlmodules/components/qml/*.qml`) with **zero C++ compilation**, **zero Android SDK/NDK**, and **zero emulator**.

---

## Launch Command (Linux / macOS / Windows)

```bash
qml6 -I krita-anima-figma/preview krita-anima-figma/preview/MockLauncher.qml
```

> Requires only a stock Qt 6 `qml6` runtime binary on your `PATH`.

---

## Visual QA Checklist

- [ ] **Viewport Switcher:** Switch between `Phone (390×844)`, `Tablet (1180×820)`, and `Desktop (1536×864)` and confirm no clipped controls or overlapping bars.
- [ ] **Gallery Screen:** Switch to `Gallery`, tap `+` to open the **New Canvas** preset sheet, and verify 2-column (Phone) vs. multi-column (Tablet/Desktop) grid adaptation.
- [ ] **TopBar & Thumb Sidebar (Tablet/Desktop):** Tap `Flip Sidebar` to mirror Left/Right; drag Size/Opacity sliders and confirm live numeric badges appear only while dragging.
- [ ] **Popovers & Animations:** Open `Actions` (check `More Krita Tools & Settings…` under `Prefs`), `Adjust` (select an adjustment to verify live bottom slider bar + `Filter Layer` toggle), `Brush Library & Studio`, `Color Studio` (test `Detach` mini-palette), `Layers Drawer` (test swipe-left quick actions, 2-finger swipe-right Alpha Lock, Blend Mode picker, `+` Smart Layer menu), and `Tool Options`. Verify smooth `enter:`/`exit:` fade+scale transitions.
- [ ] **Contextual Bars & Overlays:** Toggle `Selection Bar`, `Transform Bar` (with `Mask` toggle), `Color-Drop`, `Quick Menu`, `Loupe` (offset split ring), and `Toast`.
- [ ] **Phone Compact Mode (`390×844`):** Confirm `TopBar` and `ThumbSidebar` hide automatically, `PhoneBottomBar` anchors at the bottom, and bottom sheets show the swipe-down dismiss handle.
- [ ] **Auto-Dismiss:** Tap empty checkerboard canvas area while a popover/drawer is open and verify it dismisses cleanly.
