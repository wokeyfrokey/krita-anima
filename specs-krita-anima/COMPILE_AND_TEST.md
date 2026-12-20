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
  -DBUILD_WITH_QT6=ON \
  -DALLOW_UNSTABLE=QT6 \
  -DBUILD_TESTING=OFF \
  -DCMAKE_BUILD_TYPE=RelWithDebInfo
cmake --build build-qt6 --parallel
```

> **Note (verified on `fix/engine-build-blockers`):** `-DQT_MAJOR_VERSION=6` alone does **not** work on this tree — `CMakeLists.txt` forces `QT_MAJOR_VERSION` back to `5` unless `BUILD_WITH_QT6` is set (`CMakeLists.txt:472-479`), and `BUILD_WITH_QT6` additionally requires `-DALLOW_UNSTABLE=QT6` (`CMakeLists.txt:380`) before it aborts. These are the exact flags Krita's own `windows-build-qt6` CI job uses (`build-tools/ci-scripts/windows.yml`).

> **Windows compiler is clang/llvm-mingw, NOT MSVC (proven from CI sources):** the Qt6 Windows CI image `krita-windows-clang21-twinpy` (`ci-images/krita-windows-clang21-twinpy/build-stage3.ps1`) installs **`llvm-mingw-20251118-ucrt-x86_64`** (clang 21.1.6, target `x86_64-w64-windows-gnu`) and prepends it to PATH; the prebuilt `Qt6Core.dll` from `transition.now/qt6` depends on `libc++.dll`/`libunwind.dll` (Qt was built with the `win32-clang-g++` mkspec, `krita-deps-management/ext_qt/CMakeLists.txt:26`). MSVC/`vcvars64` cannot link against these libc++-ABI libs. Local reproduction:
>
> 1. Unpack `llvm-mingw-20251118-ucrt-x86_64.zip` to `C:\tools`, plus portable CMake 3.31.8 and ninja (the versions the CI image pins).
> 2. Wrapper batch: `call krita-env.bat` **first** (its `PATH=` line is a literal snapshot that clobbers preprended dirs), then `set PATH=<cmake>;<ninja>;<llvm-mingw>\bin;<llvm-mingw>\x86_64-w64-mingw32\bin;%PATH%`, then `set EXTERNALS_DOWNLOAD_DIR=` — the env file snapshots that var from the deps-fetch session and the vendored `raqm` `ExternalProject_Add` embeds it unescaped (`Invalid character escape '\k'`).
> 3. Configure with explicit `-DCMAKE_C_COMPILER=<llvm-mingw>/bin/clang.exe -DCMAKE_CXX_COMPILER=<llvm-mingw>/bin/clang++.exe`. With the wrapper active, `qtpaths.exe` resolves (the `0xc0000135` / missing-`libc++.dll` failure disappears) and `find_package(KF6 6.25.0)` succeeds.

### Dependency Provisioning (Windows, no Craft needed)

Krita's Windows Qt 6 CI consumes **prebuilt Binary Factory packages** instead of building deps from source (there is no winget package for Craft either). Verified local flow:

```powershell
git clone -b transition.now/qt6 --depth 1 https://invent.kde.org/packaging/krita-deps-management.git C:\krita-qt6-build\krita-deps-management
git clone --depth 1 https://invent.kde.org/packaging/krita-ci-utilities.git C:\krita-qt6-build\krita-deps-management\ci-utilities
python -m venv C:\krita-qt6-build\venv
C:\krita-qt6-build\venv\Scripts\python.exe -m pip install -r C:\krita-qt6-build\krita-deps-management\requirements.txt -r C:\krita-qt6-build\krita-deps-management\ci-utilities\requirements-windows.txt
# generate the qt6 .kde-ci.yml (CI replaces the tracked one; back it up first)
C:\krita-qt6-build\venv\Scripts\python.exe -s krita-deps-management\tools\replace-branch-in-seed-file.py krita-deps-management\latest\krita-deps.yml -p -o branch-corrected-deps.yml -d transition.now/qt6
C:\krita-qt6-build\venv\Scripts\python.exe -s krita-deps-management\tools\generate-deps-file.py -s branch-corrected-deps.yml -o .kde-ci.yml
# fetch + unpack all prebuilt deps, then emit krita-env.bat
C:\krita-qt6-build\venv\Scripts\python.exe -u -s krita-deps-management\ci-utilities\run-ci-build.py --project krita --branch <krita-branch> --platform Windows/Qt5/Shared --only-env -e C:\krita-qt6-build\krita-env
```

Gotchas found by evidence: do **not** set `KDECI_GLOBAL_CONFIG_OVERRIDE_PATH` when building krita itself (list-form `PostInstallScripts` crashes the dict merge in `CommonUtils.recursiveUpdate`); keep `KDECI_REPO_METADATA_PATH` pointing at the deps repo's `repo-metadata/`; Qt 6 CI still passes `--platform Windows/Qt5/Shared` (the Qt version is driven entirely by the generated `.kde-ci.yml` deps branch).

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
