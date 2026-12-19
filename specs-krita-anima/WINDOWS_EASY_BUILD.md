# Krita Anima — Easy Windows Preview & Build Guide

Zero manual C++ compiling is required to preview the UI; a full Windows `.exe` is built in the cloud.

## Option A — Double-Click Preview (2 min)

**Primary — `auto-preview.bat` (self-installing):**

1. Double-click `krita-anima-figma\preview\auto-preview.bat`.
2. The script checks `C:\Qt\6.8.0\msvc2022_64\bin\qml.exe` (Qt 6 name; legacy `qml6.exe` also probed, then `PATH`).
   If Qt 6 is missing it auto-installs it once: `python -m pip install aqtinstall`, then
   `python -m aqt install-qt windows desktop 6.8.0 win64_msvc2022_64 -O C:\Qt`
   (~700 MB–1.2 GB download, first run only — no Visual Studio, no C++ compiling, no CMake configure).
3. It then launches `MockLauncher.qml` with the preview directory as its QML import path (`-I`).
   The only prerequisite is Python from python.org on `PATH` for the one-time install.

**Passive alternative — `launch-preview.bat`:** for PCs that already have Qt 6 installed.
It only locates `qml.exe` / `qml6.exe` (`PATH` or `C:\Qt\*\msvc2022_64\bin`) and launches the preview,
printing the two aqtinstall commands (without running them) if Qt 6 is missing.

The launcher window shows the full interactive UI shell (top chrome, canvas viewport,
gallery, thumb sidebar, layers drawer) driven entirely by `MockData.qml`.

## Option B — Windows `.exe` (`x64` & `arm64`)

- **Architecture notes:** `x64` builds run natively on AMD64 PCs and also run on ARM64
  Windows 11 devices through Microsoft's built-in x64 emulation, so a single `x64`
  installer covers both desktop classes today; a native `arm64` build is optional and
  selected via the `arch` input on the workflow.
- **Cloud build:** run the `Windows EXE Draft (Manual)` workflow
  (`.github/workflows/windows-exe-draft.yml`) from the Actions tab — it is
  `workflow_dispatch`-only, so nothing compiles unless you click it. The Craft/CMake
  steps are pre-written but commented out; enable them once the KDE Craft Qt 6 toolchain
  and Krita's 3rdparty dependency cache are attached to the runner.
- **Installer wrapper:** after the build produces `build\bin\krita.exe` (configure with
  `-DQT_MAJOR_VERSION=6 -DBUILD_TESTING=OFF`), run
  `windeployqt --qmldir qmlmodules\components\qml build\bin\krita.exe` to bundle the Qt 6
  runtime, then feed the resulting `bin` tree to an Inno Setup script
  (`iscc packaging/windows/krita-anima-setup.iss`) to produce
  `krita-anima-setup.exe` — a standard Windows installer with Start-menu shortcut and
  file associations.

## Pre-Compile Note

Before any C++ compile, confirm `GalleryScreen.qml`, `ThumbSidebar.qml`, and
`LayersDrawer.qml` remain listed inside the Qt 6 block of
`qmlmodules/components/CMakeLists.txt` (the `if (QT_MAJOR_VERSION STREQUAL "6")`
resource section). Keeping them Qt 6-gated guarantees Qt 5 / legacy Android configure
passes never try to package Anima-only QML. `bash krita-anima-figma/scripts/upstream-check.sh`
verifies this boundary automatically after every upstream merge.
