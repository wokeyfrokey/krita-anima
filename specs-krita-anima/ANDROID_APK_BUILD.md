# Android APK Build & Signing Runbook (`v2.0.0-rc.1-apk-ready`)

Repeatable steps for building, signing, and sideloading a Qt 6 Android APK of `krita-anima`.

---

## Verified Packaging Configuration

Matches `packaging/android/apk/build.gradle` and `packaging/android/apk/AndroidManifest.xml`:

| Setting | Value |
| :--- | :--- |
| **Qt Version** | Qt 6.x Android (`-DQT_MAJOR_VERSION=6`) |
| **`minSdkVersion`** | `24` (Android 7.0) |
| **`targetSdkVersion`** | `36` |
| **`buildToolsVersion`** | `"36.0.0"` |
| **`ndkVersion`** | `"27.3.13750724"` |
| **Primary ABI** | `arm64-v8a` (optional `x86_64` for emulators) |
| **`<supports-screens>`** | `smallScreens="true"`, `normalScreens="true"`, `largeScreens="true"`, `xlargeScreens="true"` |

---

## Prerequisites

- **JDK 17** (`JAVA_HOME`)
- **Android SDK** with platform `android-36`, `build-tools;36.0.0`, and `platform-tools` (`ANDROID_SDK_ROOT`)
- **Android NDK** `27.3.13750724` (`ANDROID_NDK_ROOT`)
- **Qt 6.x Android kit** (e.g. `android_arm64_v8a`) plus matching desktop host Qt (`QT_ANDROID_ROOT`, optional `QT_HOST_PATH`)
- **CMake & Ninja**

---

## Keystore Creation (Never Commit Keystores or Passwords!)

### Debug Keystore (Auto-managed or Manual)
Android Gradle uses `~/.android/debug.keystore` automatically for `--debug` builds.

### Release Keystore (One-Time Setup)
```bash
keytool -genkeypair -v \
  -keystore ~/krita-anima-release.jks \
  -keyalg RSA -keysize 4096 -validity 10000 \
  -alias krita-anima
```

Export signing variables in your local shell (never commit them to git):

```bash
export KEYSTORE_PATH="$HOME/krita-anima-release.jks"
export KEYSTORE_PASS="<your-store-password>"
export KEY_ALIAS="krita-anima"
export KEY_PASS="<your-key-password>"
```

---

## Build Commands

### Debug APK (`arm64-v8a`)
```bash
export QT_ANDROID_ROOT="/opt/Qt/6.7.3/android_arm64_v8a"
export ANDROID_SDK_ROOT="$HOME/Android/Sdk"
export ANDROID_NDK_ROOT="$ANDROID_SDK_ROOT/ndk/27.3.13750724"
export JAVA_HOME="/usr/lib/jvm/java-17-openjdk-amd64"

bash packaging/android/anima-build-apk.sh --debug --abi arm64-v8a
```

### Release Signed APK (`arm64-v8a`)
```bash
bash packaging/android/anima-build-apk.sh --release --abi arm64-v8a
```

### Sideload via ADB
```bash
adb devices
adb install -r build-android-qt6/android-build/build/outputs/apk/debug/*.apk
```

---

## Troubleshooting Checklist

- **Missing Qt 6 QML plugins at runtime:** Confirm `org.krita.components` Qt 6 block is built and `Qt::Quick` / `Qt::QuickControls2` are bundled by `androiddeployqt`.
- **GLES3 context or flicker over `KisOpenGLCanvas2`:** Verify device supports OpenGL ES 3.0+; if compositing stalls under `QQuickWidget`, follow the Phase 2 Go/No-Go gate in `MILESTONES.md`.
- **Stylus vs. touch / palm rejection issues:** Check `adb logcat | grep -iE "krita|qt|tablet|proximity"` and confirm `tabletIsInProximity` events arrive in `KisInputEventsEater`.
- **C++ JNI Qt 5 references:** Complete the remaining Phase 1 JNI follow-up migrating `"org/qtproject/qt5/android/QtNative"` strings in `libs/global/KisAndroidUtils.cpp`, `libs/global/KisAndroidExitInfo.cpp`, `libs/ui/KisMainWindow.cpp`, and `libs/ui/animation/KisAndroidMediaEncoderRunnable.cpp`.
