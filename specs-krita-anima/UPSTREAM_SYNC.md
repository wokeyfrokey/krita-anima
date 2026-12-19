# Upstream Krita Sync & Fork Boundary Guide (`v1.7.5`)

> **Purpose:** Keep future `upstream/master` Krita merges predictable and low-conflict by enforcing a strict boundary between `krita-anima`-owned modules and minimal upstream touchpoints.

---

## 1. Fork Boundary

### Anima-Owned (Safe to evolve freely)
- `qmlmodules/components/*` — All new `krita-anima` C++ `QML_ELEMENT` facades, headers (`AnimaBrushKeys.h`, `AnimaFeatureFlags.h`, `CloudSyncProvider.h`), and `qmlmodules/components/qml/*.qml` views registered inside `if (QT_MAJOR_VERSION STREQUAL "6")`.
- `specs-krita-anima/*` — Roadmap, UI spec, testing log, and this sync guide.
- `krita-anima-figma/*` — Figma MCP templates, W3C tokens, component maps, zero-compile `qml6` mock previewer, and sync check scripts.
- `libs/global/KisAndroidPlatformInterface.h` — Abstract Android platform hook interface.
- `packaging/android/apk/AndroidManifest.xml` — `<supports-screens>` phone enablement (`normalScreens="true"`, `smallScreens="true"`), Qt 6 bindings, and API 28-scoped `WRITE_EXTERNAL_STORAGE`.

### Minimal Upstream Touchpoints (Review on every merge/rebase)

| Area | Modified Files (from `pre-refactor-baseline`) | Why Modified |
| :--- | :--- | :--- |
| **Root Build / Docs** | `CMakeLists.txt`, `.gitignore`, `README.android.md` | Default `QT_MAJOR_VERSION=6` on Android; ignore `.env` / local MCP overrides; sync SDK/NDK docs |
| **Android Packaging** | `packaging/android/apk/{AndroidManifest.xml,build.gradle,proguard-rules.pro}`, `src/org/krita/android/{MainActivity,ConfigsManager,DonationHelper}.java` | Migrate off `org.qtproject.qt5.android.*`; remove `renderScript`; guard `QtSurface` reflection |
| **Android Scaling** | `libs/ui/KisAndroidScaling.cpp` | Gate patched `QPlatformScreen::densityAdjustment` off on Qt 6 builds |
| **Phase 3 — `libs/resources/`** | `CMakeLists.txt`, `KisRequiredResourcesOperators.cpp`, `KisResourceCacheDb.cpp`, `KisResourceLoaderRegistry.cpp`, `KisResourceLocator.cpp`, `KisResourceStorage.cpp`, `KoResourceBundle.cpp`, `KoResourceServer.h` | Removed `Qt::Widgets`, dead `QMessageBox` includes, and `QApplication` includes |
| **Phase 3 — `libs/command/`** | `CMakeLists.txt`, `kundo2stack.{h,cpp}` | Removed `kritawidgetutils` and dead `KisKActionCollection` overloads; `Qt6::Gui` on Qt 6 |
| **Phase 3 — `libs/image/`** | `CMakeLists.txt`, 8 `QApplication` → `QCoreApplication` files, 11 `<KoIcon.h>` removals, `filter/kis_filter_configuration.cc`, moved `kis_hdr_metadata_models.{h,cpp}` to `libs/ui/dialogs/` | Removed `kritawidgets` `PUBLIC` link and unused `QApplication` / `KoIcon.h` includes |
| **Phase 3 — `libs/ui/`** | `CMakeLists.txt`, `dialogs/kis_dlg_image_properties.cc`, `dialogs/kis_hdr_metadata_models.{h,cpp}` | Host for `KisHDRMetadataModel` moved out of `libs/image/` |
| **Phase 3 — `libs/flake/`** | `CMakeLists.txt`, `KoDockRegistry.cpp`, `KoDrag.cpp`, `KoShapeManager.cpp`, `KoSvgPaste.cpp`, `KoToolBase.cpp`, `KoToolProxy.cpp`, `text/KoFontRegistry.cpp`, `text/KoSvgTextShapeOutlineHelper.cpp` | Removed unused `Qt::OpenGLWidgets` (`PRIVATE`) and `QApplication` includes |
| **QML CMake Registration** | `qmlmodules/components/CMakeLists.txt` | Qt 6-gated registration of all Anima facades/headers/QML files |

---

## 2. Repeatable Upstream Merge / Rebase Runbook

```bash
# 1. Fetch latest upstream Krita commits
git fetch upstream

# 2. Create a dated sync branch from current krita-anima HEAD
git checkout -b sync/upstream-YYYY-MM

# 3. Merge upstream/master (prefer merge over rebase for shared branches)
git merge upstream/master

# 4. Run the read-only boundary & hygiene verification script
bash krita-anima-figma/scripts/upstream-check.sh

# 5. Visually sanity-check QML views with zero compilation
qml -style Basic -I krita-anima-figma/preview krita-anima-figma/preview/MockLauncher.qml
```

If a merge conflict occurs in `qmlmodules/components/CMakeLists.txt`, keep upstream additions outside Anima's block and preserve all Anima sources strictly inside `if (QT_MAJOR_VERSION STREQUAL "6")`.

---

## 3. Rules for Future `v2.0.0` Features

1. **QML-First Isolation:** All new UI lives strictly under `qmlmodules/components/qml/` and is registered inside `if (QT_MAJOR_VERSION STREQUAL "6")` in `qmlmodules/components/CMakeLists.txt`.
2. **Round-Trip Safe Brush Keys:** Any new brush parameter must use the `anima/*` prefix defined in [`qmlmodules/components/AnimaBrushKeys.h`](../qmlmodules/components/AnimaBrushKeys.h) so `.kpp` and `.kra` files stay compatible with desktop Krita.
3. **Platform & Cloud Abstraction:** New platform/cloud code must sit behind [`CloudSyncProvider`](../qmlmodules/components/CloudSyncProvider.h) or [`KisAndroidPlatformInterface`](../libs/global/KisAndroidPlatformInterface.h)—never scatter raw `Q_OS_ANDROID` conditionals inside core engine libs.
4. **Centralized Feature Flags:** Gate new modes and experimental UI behind [`qmlmodules/components/AnimaFeatureFlags.h`](../qmlmodules/components/AnimaFeatureFlags.h) so any feature can be toggled in one place after an upstream merge.
