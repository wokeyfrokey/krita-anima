#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Qt 6 Android APK build helper for krita-anima.
set -euo pipefail

MODE="debug"
ABI="arm64-v8a"
BUILD_DIR="${PWD}/build-android-qt6"
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"

usage() {
    cat <<'EOF'
Usage: packaging/android/anima-build-apk.sh [--debug | --release] [--abi <arm64-v8a|x86_64>] [--build-dir <path>]

Required environment variables:
  QT_ANDROID_ROOT   Path to Qt 6 Android kit (e.g. /opt/Qt/6.7.3/android_arm64_v8a)
  ANDROID_SDK_ROOT  Path to Android SDK root
  ANDROID_NDK_ROOT  Path to Android NDK root (recommended: 27.3.13750724)
  JAVA_HOME         Path to JDK 17+

Additional environment variables for --release:
  KEYSTORE_PATH     Path to release keystore (.jks / .keystore)
  KEYSTORE_PASS     Keystore password (never commit!)
  KEY_ALIAS         Signing key alias
  KEY_PASS          Signing key password (never commit!)
EOF
}

while [[ $# -gt 0 ]]; do
    case "$1" in
        --debug)     MODE="debug"; shift ;;
        --release)   MODE="release"; shift ;;
        --abi)       ABI="${2:?Missing value for --abi}"; shift 2 ;;
        --build-dir) BUILD_DIR="${2:?Missing value for --build-dir}"; shift 2 ;;
        -h|--help)   usage; exit 0 ;;
        *)           echo "ERROR: Unknown option: $1" >&2; usage; exit 1 ;;
    esac
done

case "$ABI" in
    arm64-v8a|x86_64) ;;
    *) echo "ERROR: --abi must be arm64-v8a or x86_64 (got: $ABI)" >&2; exit 1 ;;
esac

missing=()
for var in QT_ANDROID_ROOT ANDROID_SDK_ROOT ANDROID_NDK_ROOT JAVA_HOME; do
    if [[ -z "${!var:-}" ]]; then
        missing+=("$var")
    fi
done

if [[ "${MODE}" == "release" ]]; then
    for var in KEYSTORE_PATH KEYSTORE_PASS KEY_ALIAS KEY_PASS; do
        if [[ -z "${!var:-}" ]]; then
            missing+=("$var")
        fi
    done
fi

if [[ ${#missing[@]} -gt 0 ]]; then
    echo "ERROR: Missing required environment variable(s): ${missing[*]}" >&2
    usage
    exit 1
fi

if ! command -v cmake >/dev/null 2>&1 || ! command -v ninja >/dev/null 2>&1; then
    echo "ERROR: Both cmake and ninja must be installed and on PATH." >&2
    exit 1
fi

BUILD_TYPE="Debug"
GRADLE_TASK="assembleDebug"
if [[ "${MODE}" == "release" ]]; then
    BUILD_TYPE="Release"
    GRADLE_TASK="assembleRelease"
fi

echo "=== Configuring krita-anima (Qt 6 Android, ${MODE}, ABI=${ABI}) ==="
cmake -S "${REPO_ROOT}" -B "${BUILD_DIR}" -G Ninja \
    -DCMAKE_BUILD_TYPE="${BUILD_TYPE}" \
    -DQT_MAJOR_VERSION=6 \
    -DBUILD_TESTING=OFF \
    -DANDROID_ABI="${ABI}" \
    -DANDROID_SDK_ROOT="${ANDROID_SDK_ROOT}" \
    -DANDROID_NDK="${ANDROID_NDK_ROOT}" \
    -DCMAKE_PREFIX_PATH="${QT_ANDROID_ROOT}" \
    -DCMAKE_TOOLCHAIN_FILE="${ANDROID_NDK_ROOT}/build/cmake/android.toolchain.cmake" \
    -DQT_HOST_PATH="${QT_HOST_PATH:-$(dirname "${QT_ANDROID_ROOT}")/gcc_64}"

echo "=== Building krita-anima ==="
cmake --build "${BUILD_DIR}" --parallel

ANDROIDDEPLOYQT="${QT_ANDROID_ROOT}/bin/androiddeployqt"
if [[ ! -x "${ANDROIDDEPLOYQT}" && -n "${QT_HOST_PATH:-}" ]]; then
    ANDROIDDEPLOYQT="${QT_HOST_PATH}/bin/androiddeployqt"
fi

DEPLOY_ARGS=(
    --input "${BUILD_DIR}/android-krita-deployment-settings.json"
    --output "${BUILD_DIR}/android-build"
    --android-platform android-36
    --jdk "${JAVA_HOME}"
    --gradle
)

if [[ "${MODE}" == "release" ]]; then
    DEPLOY_ARGS+=(
        --release
        --sign "${KEYSTORE_PATH}" "${KEY_ALIAS}"
        --storepass "${KEYSTORE_PASS}"
        --keypass "${KEY_PASS}"
    )
fi

if [[ -x "${ANDROIDDEPLOYQT}" ]]; then
    echo "=== Running androiddeployqt (${GRADLE_TASK}) ==="
    "${ANDROIDDEPLOYQT}" "${DEPLOY_ARGS[@]}"
else
    echo "WARN: androiddeployqt not found; run Gradle manually inside ${BUILD_DIR}/android-build (${GRADLE_TASK})." >&2
fi

echo "=== Done (${MODE}, ${ABI}) ==="
echo "Output APKs (if generated):"
find "${BUILD_DIR}" -name "*.apk" 2>/dev/null || true
