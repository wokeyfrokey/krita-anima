#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Read-only QML <-> MockData <-> C++ facade contract checker for krita-anima.

Enforces the 3-step control contract (see AGENTS.md):
  1. Every `property var <name>Facade|Model|Bridge|Handler` used by an Anima QML
     component must have an identically named mirror property in
     krita-anima-figma/preview/MockData.qml -- directly, or via an alias
     binding from a parent (e.g. `menuFacade: root.radialMenuFacade`)
     (else: ERROR, preview breaks).
  2. A mapped Kis* C++ class should exist in qmlmodules/components and be listed
     inside the Qt 6 block of qmlmodules/components/CMakeLists.txt
     (missing class: WARNING = "not wired to C++ yet", log in
     specs-krita-anima/TESTING.md; class exists but not Qt6-gated: ERROR).
  3. Facade-shaped C++ classes with no QML consumer: WARNING (dead wiring).
"""

from __future__ import annotations

import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
QML_DIR = ROOT / "qmlmodules" / "components" / "qml"
MOCK_QML = ROOT / "krita-anima-figma" / "preview" / "MockData.qml"
CPP_DIR = ROOT / "qmlmodules" / "components"
CMAKE = CPP_DIR / "CMakeLists.txt"

# Component files in the parity scan set (kept in sync with check-ui-parity.py).
ANIMA_QML_NAMES = {
    "GlassSurface.qml", "PillButton.qml", "CapsuleSlider.qml", "IosSwitch.qml",
    "PopoverCard.qml", "AnimaIcon.qml", "TopBar.qml", "ThumbSidebar.qml",
    "ActionsPopover.qml", "AdjustmentsPopover.qml", "ToolOptionsPopover.qml",
    "BrushLibraryPopover.qml", "ColorStudioPopover.qml", "LayersDrawer.qml",
    "SelectionBar.qml", "TransformBar.qml", "PhoneBottomBar.qml",
    "RadialQuickMenu.qml", "EyedropperLoupe.qml", "GalleryScreen.qml",
    "AnimationTimelineDock.qml", "ComicModePill.qml", "AnimaCanvasShell.qml",
    "ColorDropOverlay.qml", "StatusToast.qml", "SetupWizard.qml",
    "DesktopShortcuts.qml", "ComicPagesDrawer.qml", "ComicDialogueDrawer.qml",
    "PerspectivePopover.qml", "DrawerShell.qml", "FloatingSurface.qml",
    "ReadingOrderToggle.qml",
}

# Explicit QML facade property -> C++ class name (not mechanically derivable,
# e.g. layersModel -> KisLayersDrawerModel). New controls must extend this map
# in the same commit that adds the Kis*Facade.{h,cpp} pair.
FACADE_TO_CLASS = {
    "topBarFacade": "KisTopBarFacade",
    "thumbSidebarFacade": "KisThumbSidebarFacade",
    "layersModel": "KisLayersDrawerModel",
    "brushModel": "KisBrushLibraryModel",
    "colorFacade": "KisColorStudioFacade",
    "radialMenuFacade": "KisRadialMenuFacade",
    "loupeFacade": "KisEyedropperLoupeFacade",
    "actionsFacade": "KisActionsFacade",
    "adjustmentsFacade": "KisAdjustmentsFacade",
    "selectionFacade": "KisSelectionBarFacade",
    "transformFacade": "KisTransformBarFacade",
    "toolOptionsFacade": "KisToolOptionsFacade",
    "studioModeFacade": "KisStudioModeFacade",
    "timelineFacade": "KisAnimationTimelineFacade",
    "comicFacade": "KisComicModeFacade",
    "setupWizardFacade": "KisSetupWizardFacade",
    "legacyDialogBridge": "KisLegacyDialogBridge",
    "galleryModel": "KisGalleryModel",
    "comicPagesModel": "KisComicPagesModel",
    "comicDialogueModel": "KisComicDialogueModel",
    "perspectiveFacade": "KisPerspectiveFacade",
}

CONTRACT_SUFFIX = re.compile(r"(Facade|Model|Bridge|Handler)$")
QML_PROP = re.compile(r"property\s+(?:var|QtObject)\s+(\w+)\s*:")


def strip_comments(text: str) -> str:
    text = re.sub(r"//.*", "", text)
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    return text


def main() -> int:
    # Layer 1: facades consumed by QML components + alias bindings found in
    # the whole qml tree and the preview harness (component-local property
    # names bridged to a canonical MockData name by a parent).
    used: dict[str, str] = {}
    files = [QML_DIR / n for n in sorted(ANIMA_QML_NAMES) if (QML_DIR / n).exists()]
    preview_dir = ROOT / "krita-anima-figma" / "preview"
    files += sorted(preview_dir.glob("*.qml")) if preview_dir.exists() else []
    alias: dict[str, str] = {}
    bind_re = re.compile(r"\b(\w+(?:Facade|Model|Bridge|Handler))\s*:\s*[\w.]*?\b(\w+(?:Facade|Model|Bridge|Handler))\b")
    for p in files:
        code = strip_comments(p.read_text(encoding="utf-8"))
        for m in bind_re.finditer(code):
            lhs, rhs = m.group(1), m.group(2)
            if lhs != rhs:
                alias.setdefault(lhs, rhs)
        if p.parent == QML_DIR:
            for m in QML_PROP.finditer(code):
                prop = m.group(1)
                if CONTRACT_SUFFIX.search(prop):
                    used.setdefault(prop, p.name)

    # Layer 2: MockData mirror names (any property type, root level included).
    mock_props: set[str] = set()
    if MOCK_QML.exists():
        for m in re.finditer(r"property\s+\w+\s+(\w+)\s*:", strip_comments(MOCK_QML.read_text(encoding="utf-8"))):
            mock_props.add(m.group(1))

    # Layer 3: C++ classes + Qt 6 gated source list.
    cpp_classes = {m.group(1) for m in re.finditer(r"^class\s+(?:\w+\s+)?(\w+)\s*[:;{]",
                    "\n".join(h.read_text(encoding="utf-8") for h in CPP_DIR.glob("*.h")), re.M)}
    qt6_sources: set[str] = set()
    if CMAKE.exists():
        cmake_text = CMAKE.read_text(encoding="utf-8")
        qt6_block = cmake_text.split('if (QT_MAJOR_VERSION STREQUAL "6")', 1)
        if len(qt6_block) > 1:
            qt6_block = qt6_block[1].split("else ()", 1)[0]
            qt6_sources = set(re.findall(r"(\w+)\.(?:h|cpp)", qt6_block))

    missing_mock: list[str] = []
    missing_cpp: list[str] = []
    ungated: list[str] = []
    for prop, consumer in sorted(used.items()):
        # Direct mirror, or an alias binding to a name MockData does define.
        effective = prop if prop in mock_props else alias.get(prop, "")
        if effective not in mock_props:
            missing_mock.append(f"{prop} (used by {consumer}) has no MockData.qml mirror or alias")
            effective = alias.get(prop, prop)
        cls = FACADE_TO_CLASS.get(effective)
        if cls is None:
            missing_cpp.append(f"{effective} (used by {consumer}) is not in FACADE_TO_CLASS / has no Kis* class")
            continue
        if cls not in cpp_classes:
            missing_cpp.append(f"{effective} -> {cls} not found in qmlmodules/components/*.h")
            continue
        if cls not in qt6_sources:
            ungated.append(f"{cls} is not listed inside the Qt 6 block of CMakeLists.txt")

    # Reverse: facade-shaped C++ classes nobody consumes.
    mapped_classes = set(FACADE_TO_CLASS.values())
    dead_cpp = [
        c for c in sorted(cpp_classes)
        if CONTRACT_SUFFIX.search(c) and c in mapped_classes and
        next((p for p, k in FACADE_TO_CLASS.items() if k == c), "") not in used
    ]

    print("=== krita-anima Facade Contract Check ===")
    print(f"Facades consumed by QML: {len(used)}")
    print(f"1. Missing MockData mirror   : {len(missing_mock)}")
    for item in missing_mock:
        print(f"   - ERROR {item}")
    print(f"2. Missing C++ facade        : {len(missing_cpp)}")
    for item in missing_cpp:
        print(f"   - WARN  {item} (add to specs-krita-anima/TESTING.md unwired list)")
    print(f"3. Qt 6 CMake gating         : {len(ungated)}")
    for item in ungated:
        print(f"   - ERROR {item}")
    print(f"4. Facade classes w/o consumer: {len(dead_cpp)}")
    for item in dead_cpp:
        print(f"   - WARN  {item}")

    errors = len(missing_mock) + len(ungated)
    warnings = len(missing_cpp) + len(dead_cpp)
    print(f"=== Summary: {errors} error(s), {warnings} warning(s) ===")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
