# UI Handoff — Anima live shell → DeepSeek session

Date: 2026-12-21. Prepared by the previous agent session. This file is the
authoritative starting point for UI fidelity work; read AGENTS.md first — its
token-sync + 3-step facade contract + verification gates remain binding.

## 1. What is DONE and verified (do not redo)

| Fact | Evidence |
|---|---|
| Live shell mounts & renders inside desktop Krita | Commits `6d6a766b30`..`9ccaf762e7` on `fix/engine-build-blockers`; runtime stderr: 0 QML errors |
| `QByteArrayLiteral(var)` parse bug (fed 7 bytes) | Fixed: `QByteArray(kShellBindingQml)` in `libs/ui/AnimaShellOverlay.cpp` |
| `AnimaTokens` singleton in generated qmldir | `set_source_files_properties(... QT_QML_SINGLETON_TYPE TRUE)` in `qmlmodules/components/CMakeLists.txt` Qt6 block; deployed qmldir line 43: `singleton AnimaTokens 1.0 AnimaTokens.qml` |
| Phase 3D host: full-window overlay, scoped `QQuickStyle::setStyle("Basic")` (restores Fusion for Krita's own widgets) | `libs/ui/AnimaHostController.cpp`, commit `9ccaf762e7` |
| Shell pinned to design viewport 1180×820 centered (inline binding wrapper `Item{ AnimaCanvasShell{...} }`) | `AnimaShellOverlay.cpp` `kShellBindingQml`, commit `7702fee1ec` |
| Gates G1–G4 all exit 0 at HEAD | run `krita-anima-figma\scripts\check-all.cmd` to confirm |

Build loop: `C:\krita-qt6-build\rebuild-kritaui.cmd` (detached; log
`build-qa.log`; deploys `_install\bin\libkritaui.dll`). Launch for testing:
`_install\bin\krita.com` **from the `_install` tree only** (build tree
`fork qFatal`s), capture stderr; kill all `krita*` processes before copying DLLs.
Qt in use is **6.11.3** (`C:\krita-qt6-build\krita\_install\bin`), NOT `C:\Qt\6.8.0`.

## 2. The open problem (DeepSeek's job)

User report after all of the above: **"ISNT CLOSE to the Figma UI"** and
after the 1180×820 pin: **"no ui changes."** Interpretations to test, in order:

1. **The 1180×820 pin may not be observable**: on the user's window the shell
   may already have been ≤ design size, or the transparent letterbox reads as
   "same as before". First action: launch Krita, screenshot the window, and
   verify the shell item's actual geometry (`qDebug()` the shell's
   `width/height/x/y` from the root object after mount, or use
   `QT_QUICK_CONTROLS_STYLE=Basic` offscreen qml.exe probe of
   `krita-anima-figma/preview/MockLauncher.qml` as the reference render to diff
   against live).
2. **Figma reference is not machine-available here**: `FIGMA_FILE_KEY` /
   `FIGMA_ACCESS_TOKEN` are unset on this machine (repo keeps `${...}`
   placeholders — never inline real values). Ask the user for the file key +
   token env setup or for two local screenshots (live window + target Figma
   frame). Zero remote image tool calls (get_screenshot/get_design_context are
   banned by the operating contract); metadata/variable-defs only.
3. **Content, not chrome**: facades are partly mock-backed (layers/brush
   thumbnails), `flipVertical()` is signal-only, brush size/flow external sync
   is unwireable — panels render structure but not populated Figma content.
   A "populated" Figma frame will never match an unpopulated runtime facade.
4. **Layout mode**: `AnimaCanvasShell.qml` is adaptive (`isCompact: width < 600`).
   Figma frames may depict variants the live shell at 1180 width doesn't enter.

## 3. Hard constraints for UI edits (from AGENTS.md, restated)

- Tokens: edit only `krita-anima-figma/tokens/kis-theme-tokens.json`, then
  `python krita-anima-figma/scripts/sync-figma-tokens.py`; verify `--check`.
  Never hand-edit `AnimaTokens.qml` / `qmldir` / never hardcode hex in QML.
- Every new control: identical property/method/signal names in the `*.qml`,
  `krita-anima-figma/preview/MockData.qml`, and `qmlmodules/components/Kis*Facade.{h,cpp}`
  (+ `FACADE_TO_CLASS` in `check-facade-contract.py`, + Qt6 block of
  `qmlmodules/components/CMakeLists.txt`).
- Qt6 gating: all Anima QML/facade registration stays inside
  `if (QT_MAJOR_VERSION STREQUAL "6")`; no `kritaui → kritaqmlcomponents` link
  edge (host bridge is meta-invocation only — keep it).
- Gates after any change: G1 `sync-figma-tokens.py --check`,
  G2 `check-ui-parity.py`, G3 `upstream-check.sh` (Git Bash explicitly),
  G4 `check-facade-contract.py`.
- Preview without compiling: `krita-anima-figma\preview\auto-preview.bat`.
- Do NOT commit in any `sunny-squid` worktree; do NOT commit `test.tif`,
  keystores, tokens.

## 4. Non-UI thread still live (coordinate, don't clobber)

Android CI (`.github/workflows/android-apk-qt6.yml`, same branch): 10
dispatched runs, ladder documented to run #10 (configure now reaches KF6
detection; failure = Qt6Widgets resolution from the KDE `ext_qt` android
packages). A tarball-content probe result lands at
`C:\Users\Wax\AppData\Local\Temp\opencode\depscan\qtprobe2.out` (checks which
`ext_qt` flavor carries `cmake/Qt6Widgets/` + host tools). Engram memories
#596/#597 hold the full failure ladder. UI work needs no Android changes;
avoid pushing both at once to the same branch.

## 5. Suggested first session steps for DeepSeek

1. `git log --oneline -8` + read this file + AGENTS.md.
2. Launch `_install\bin\krita.com` with a sample image, capture stderr,
   confirm shell geometry = 1180×820 centered (add a temporary `qWarning` in
   the binding if unsure — remove before commit).
3. Ask the user for the target Figma frame (screenshots pasted locally in
   chat) and diff region-by-region; classify each delta as token / geometry /
   content-facade / layout-mode before touching any file.
4. Iterate via preview mock first (auto-preview), live build second.
