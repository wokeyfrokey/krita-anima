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

# Resolve a working Python launcher. On Windows, bare python3 often hits the
# Microsoft Store execution-alias stub (exits non-zero / opens the Store), so
# probe python3 first, then fall back to python, then py -3.
if command -v python3 >/dev/null 2>&1 && python3 -c 'import sys' >/dev/null 2>&1; then
    PY=(python3)
elif command -v python >/dev/null 2>&1 && python -c 'import sys' >/dev/null 2>&1; then
    PY=(python)
elif command -v py >/dev/null 2>&1 && py -3 -c 'import sys' >/dev/null 2>&1; then
    PY=(py -3)
else
    echo "FAIL: no working python3/python interpreter found on PATH"
    FAIL=$((FAIL + 1))
    PY=()
fi

# 1. Verify all Anima QML/C++ entries are inside Qt 6 blocks in qmlmodules/components/CMakeLists.txt
if ((${#PY[@]})) && "${PY[@]}" - <<'PY'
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
PY
then
    pass "All Anima QML/C++ entries are gated inside Qt 6 blocks"
else
    fail "Anima entries found outside Qt 6 block (see output above) or Python unavailable"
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
