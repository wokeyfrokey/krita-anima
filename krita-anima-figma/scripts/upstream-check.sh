#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Read-only post-merge verification script for krita-anima upstream syncs.
set -euo pipefail

PASS=0
FAIL=0

pass() {
    echo "PASS: $1"
    PASS=$((PASS + 1))
}

fail() {
    echo "FAIL: $1"
    FAIL=$((FAIL + 1))
}

echo "=== krita-anima Upstream Sync Boundary Check ==="

# 1. Verify all Anima QML/C++ entries are inside Qt 6 blocks in qmlmodules/components/CMakeLists.txt
python3 - <<'PY'
import pathlib, re, sys

cmake_path = pathlib.Path("qmlmodules/components/CMakeLists.txt")
lines = cmake_path.read_text().splitlines()

qt6_depth = 0
stack = []
bad = []
anima_pat = re.compile(r"(AnimaFeatureFlags|AnimaBrushKeys|CloudSyncProvider|KisLegacyDialogBridge|KisToolOptionsFacade|KisStudioModeFacade|KisAnimationTimelineFacade|KisComicModeFacade|KisTopBarFacade|KisActionsFacade|KisAdjustmentsFacade|KisSelectionBarFacade|KisTransformBarFacade|KisBrushLibraryModel|KisColorStudioFacade|KisRadialMenuFacade|KisEyedropperLoupeFacade|BrushLibraryPopover|ColorStudioPopover|RadialQuickMenu|EyedropperLoupe|TopBar|ActionsPopover|AdjustmentsPopover|SelectionBar|TransformBar|ColorDropOverlay|StatusToast|PhoneBottomBar|AnimaCanvasShell|ToolOptionsPopover|AnimationTimelineDock|ComicModePill)")

for idx, line in enumerate(lines, 1):
    stripped = line.strip()
    if stripped.startswith("if"):
        is_qt6 = 'QT_MAJOR_VERSION STREQUAL "6"' in stripped
        stack.append(is_qt6)
        if is_qt6:
            qt6_depth += 1
    elif stripped.startswith("else"):
        if stack:
            if stack[-1]:
                qt6_depth -= 1
            stack[-1] = False
    elif stripped.startswith("endif"):
        if stack:
            if stack.pop():
                qt6_depth -= 1
    elif anima_pat.search(stripped) and not stripped.startswith("#"):
        if qt6_depth == 0:
            bad.append(f"line {idx}: {stripped}")

if bad:
    print("FAIL: Anima entries found outside Qt 6 block:")
    for b in bad:
        print("  ", b)
    sys.exit(1)
print("PASS: All Anima QML/C++ entries are gated inside Qt 6 blocks")
PY
if [ $? -eq 0 ]; then
    PASS=$((PASS + 1))
else
    FAIL=$((FAIL + 1))
fi

# 2. libs/resources/ must have 0 QMessageBox / Qt::Widgets references
if rg -q "QMessageBox|Qt::Widgets|Qt\\\$\{QT_MAJOR_VERSION\}::Widgets" libs/resources/; then
    fail "libs/resources/ contains QMessageBox or Qt::Widgets references"
else
    pass "libs/resources/ has 0 QMessageBox / Qt::Widgets references"
fi

# 3. libs/command/ must have 0 kritawidgetutils / kactioncollection code/CMake references
if rg -v '^\s*//' libs/command/ | rg -q "kritawidgetutils|kactioncollection"; then
    fail "libs/command/ contains kritawidgetutils or kactioncollection code/CMake references"
else
    pass "libs/command/ has 0 kritawidgetutils / kactioncollection code/CMake links"
fi

# 4. AndroidManifest.xml must keep phone screen support enabled
if rg -q 'android:normalScreens="true"' packaging/android/apk/AndroidManifest.xml && \
   rg -q 'android:smallScreens="true"' packaging/android/apk/AndroidManifest.xml; then
    pass "AndroidManifest.xml has normalScreens=true and smallScreens=true"
else
    fail "AndroidManifest.xml missing normalScreens=true or smallScreens=true"
fi

# 5. figma-mcp-config.json must contain no real figd_ tokens
if rg -q 'figd_[A-Za-z0-9_-]{8,}' krita-anima-figma/figma-mcp-config.json; then
    fail "krita-anima-figma/figma-mcp-config.json contains a real figd_ token"
else
    pass "krita-anima-figma/figma-mcp-config.json contains no real figd_ tokens"
fi

echo "=== Summary: $PASS passed, $FAIL failed ==="
exit "$FAIL"
