# Building `krita-anima` for Android (Qt 6)

`krita-anima` targets **Qt 6** on Android (`QT_MAJOR_VERSION=6` is now the default when building with `ANDROID=ON`). Explicit `-DQT_MAJOR_VERSION=5` overrides remain available for legacy desktop CI during migration.

## Toolchain Versions (Synced with `packaging/android/apk/build.gradle`)

| Component | Version / Value |
| :--- | :--- |
| **Android Gradle Plugin (AGP)** | `8.12.0` |
| **Android NDK** | `27.3.13750724` |
| **Android Build-Tools** | `36.0.0` |
| **`minSdkVersion`** | `24` |
| **`targetSdkVersion`** | `36` |
| **Qt Major Version** | `6` (stock Qt 6 Android build; no patched `QPlatformScreen::densityAdjustment` required) |
| **Java / JDK** | JDK 17+ (matching AGP 8.12) |

## Setting Up the Android SDK & NDK

Install the required components via Android Studio's SDK Manager or `sdkmanager`:

```shell
sdkmanager --licenses
sdkmanager "platform-tools"
sdkmanager "platforms;android-36"
sdkmanager "build-tools;36.0.0"
sdkmanager "ndk;27.3.13750724"
```

## Configuring & Building with CMake (Qt 6)

```shell
cmake -B build-android-qt6 -S . \
  -DCMAKE_BUILD_TYPE=Debug \
  -DANDROID_ABI=arm64-v8a \
  -DANDROID_PLATFORM=android-24 \
  -DQT_MAJOR_VERSION=6

cmake --build build-android-qt6 --parallel
```

> **Note:** On Qt 6 Android, the app uses `org.qtproject.qt.android.bindings.QtApplication` / `QtActivity`. Deprecated `renderScript` support has been removed, and `WRITE_EXTERNAL_STORAGE` is scoped to `android:maxSdkVersion="28"`.

## Installing the APK & Viewing Logs

```shell
adb install -d -r <build-root>/krita_build_apk/build/outputs/apk/debug/krita_build_apk-debug.apk
adb logcat -s krita.MainActivity Qt
```

## Modernization Roadmap

See [`specs-krita-anima/MILESTONES.md`](specs-krita-anima/MILESTONES.md), [`specs-krita-anima/UI_SPEC.md`](specs-krita-anima/UI_SPEC.md), and [`specs-krita-anima/TESTING.md`](specs-krita-anima/TESTING.md) for the active refactoring plan and QA gates.
