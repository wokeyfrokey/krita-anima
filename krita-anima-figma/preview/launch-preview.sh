#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LAUNCHER="${SCRIPT_DIR}/MockLauncher.qml"

if command -v qml >/dev/null 2>&1; then
    echo "Launching Krita Anima Preview with qml (Qt 6)..."
    exec qml -style Basic -I "${SCRIPT_DIR}" "${LAUNCHER}"
fi
if command -v qml6 >/dev/null 2>&1; then
    echo "Launching Krita Anima Preview with qml6..."
    exec qml6 -style Basic -I "${SCRIPT_DIR}" "${LAUNCHER}"
fi

cat <<'EOF'
ERROR: qml / qml6 was not found on your PATH.

Install Qt 6 QML tools to run the zero-compile desktop preview:

  Ubuntu / Debian:
    sudo apt-get update && sudo apt-get install -y qt6-declarative-dev-tools qml6-module-qtquick qml6-module-qtquick-controls qml6-module-qtquick-layouts

  macOS (Homebrew):
    brew install qt
    export PATH="$(brew --prefix qt)/bin:$PATH"

  Windows:
    winget install Qt.QtMaintenanceTool
    # Or via aqtinstall (matches auto-preview.bat: Qt 6.8.0 / MSVC 2022 64-bit):
    pip install aqtinstall && aqt install-qt windows desktop 6.8.0 win64_msvc2022_64 -O C:\Qt

Then re-run:
  bash krita-anima-figma/preview/launch-preview.sh
EOF
exit 1
