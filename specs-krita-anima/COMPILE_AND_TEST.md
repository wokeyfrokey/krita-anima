# Compilation & Software Testing Guide

## 1. Prerequisites
- **Zero-Compile UI Preview:** Python 3 + Qt 6.8 (`qml6` / `qml.exe`)[cite: 2, 4, 6].
- **Desktop Qt 6 Compile:** CMake >= 3.22, Ninja, Qt 6 (`-DQT_MAJOR_VERSION=6`), Krita's 3rdparty dependencies (KF6, Boost, Eigen3, LCMS2, Exiv2, HarfBuzz, Freetype, Lager, Immer, Zug, Quazip)[cite: 2].
- **Android APK Compile:** Android SDK (`platform 36`, `buildTools 36.0.0`), NDK `27.3.13750724`, JDK 17, `QT_ANDROID_ROOT` with cross-compiled Krita 3rdparty prefix[cite: 2].

---

## 2. Static Verification Gates (Run Before Every Build)
On Windows, use `"C:\Program Files\Git\bin\bash.exe"` for `.sh` scripts[cite: 4].

```bash
python3 krita-anima-figma/scripts/sync-figma-tokens.py --check
python3 krita-anima-figma/scripts/check-ui-parity.py
"C:\Program Files\Git\bin\bash.exe" krita-anima-figma/scripts/upstream-check.sh
python3 krita-anima-figma/scripts/check-facade-contract.py
```

**Expected result:** All 4 exit `0` (`5 passed, 0 failed` on `upstream-check.sh`, `0 errors/0 warnings` on G2 and G4).

---

## 3. Zero-Compile QML Preview & Smoke Test

* **Windows (auto-installs Qt 6.8.0 into `C:\Qt` if missing):**
```bat
krita-anima-figma\preview\auto-preview.bat
```

* **Windows (existing Qt install):**
```bat
krita-anima-figma\preview\launch-preview.bat
```

* **macOS / Linux:**
```bash
bash krita-anima-figma/preview/launch-preview.sh
```

* **Manual Smoke Matrix:** Test `390×844` (Phone), `600×800` (Narrow Tablet), `1180×820` (Tablet), and `1536×864` (Desktop) at `uiScale` `0.75`, `1.0`, and `1.5` across `Illustration | Animation | Comic`. Verify **zero** `TypeError`, `ReferenceError`, `undefined` bindings, or binding loops in console output.

---

## 4. Desktop Qt 6 Compilation

```bash
git checkout fix/engine-build-blockers
cmake -B build-qt6 -G Ninja \
  -DQT_MAJOR_VERSION=6 \
  -DBUILD_TESTING=OFF \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build-qt6 --parallel
```

### Expected First-Build Checks

* Verify `libs/ui/AnimaHostController.cpp` compiles cleanly under Qt 6 (and that `KisMainWindow::animaHostController()` returns `nullptr` on Qt 5).
* Verify `qmlmodules/components` links `kritaresources`, `kritacommand`, `kritaflake`, and `kritaui` with **zero** circular dependency back from `kritaui`.
* Check for minor C++ include/forward-declaration or `QMetaObject::invokeMethod` signature nits and fix them in place.

---

## 5. Android `arm64-v8a` APK Build

Ensure `QT_ANDROID_ROOT`, `ANDROID_SDK_ROOT`, `ANDROID_NDK_ROOT`, and `JAVA_HOME` (JDK 17) are set, then run:

```bash
bash packaging/android/anima-build-apk.sh --debug --abi arm64-v8a
```

For release signing, supply keystore credentials **strictly via environment variables** (never commit `.jks` / `.keystore` files).

---

## 6. Runtime Software Test Checklist (Go/No-Go)

* [ ] App launches cleanly with `enableAnimaShell = true` (and falls back cleanly to standard Krita when `false`).
* [ ] **Canvas & Input:** Drawing a stylus stroke works without `QQuickWidget` swallowing touch/stylus events.
* [ ] **Undo / Redo:** `KisThumbSidebarFacade` updates `canUndo`/`canRedo` and executes `KUndo2Stack` actions.
* [ ] **Color Studio:** FG/BG color syncs bidirectionally with `KisCanvasResourceProvider` without infinite signal loops.
* [ ] **Layers Drawer:** `KisLayersDrawerModel` displays live `KisNodeModel` layers and toggles visibility/alpha lock.
* [ ] **Brush Library:** `KisBrushLibraryModel` loads `PaintOpPresets` from `KisResourceModel` and selects real `.kpp` presets.
* [ ] **Top Bar & Actions:** Save (`Ctrl+S`), Mirror, Rotate Canvas, and Eyedropper tool switching work end-to-end.
* [ ] **Touch Floor:** All interactive buttons/chips stay `>= 44×44dp` at `uiScale = 0.75`.
