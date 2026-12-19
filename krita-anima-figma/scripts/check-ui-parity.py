#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-3.0-or-later
"""Read-only Figma-to-App UI parity checker for krita-anima.

Checks:
  1. Raw unstyled Button / Slider / Switch controls without background/indicator/handle.
  2. Hardcoded hex colors outside AnimaTokens.qml (Rule: all colors flow through
     kis-theme-tokens.json -> sync-figma-tokens.py -> AnimaTokens.*). Canonical
     token matches are errors; any other quoted literal is a warning (it means a
     Figma value was never promoted to the JSON token source).
  3. AnimaIcon iconName entries missing from krita-anima-figma/mappings/icon-manifest.md.
  4. Interactive PillButton / Button controls with explicit hit targets < 44px.
"""

from __future__ import annotations

import json
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parents[2]
QML_DIR = ROOT / "qmlmodules" / "components" / "qml"
TOKENS_JSON = ROOT / "krita-anima-figma" / "tokens" / "kis-theme-tokens.json"
MANIFEST_MD = ROOT / "krita-anima-figma" / "mappings" / "icon-manifest.md"
PREVIEW_QML = ROOT / "krita-anima-figma" / "preview" / "MockLauncher.qml"

ANIMA_QML_NAMES = {
    # MUST stay byte-identical to ANIMA_QML_NAMES in check-facade-contract.py
    # (G4). Generated AnimaTokens.qml and upstream-generic Krita components
    # (AngleSelector.qml, ThemedControl.qml, ...) are intentionally excluded.
    "GlassSurface.qml",
    "PillButton.qml",
    "CapsuleSlider.qml",
    "IosSwitch.qml",
    "PopoverCard.qml",
    "AnimaIcon.qml",
    "TopBar.qml",
    "ThumbSidebar.qml",
    "ActionsPopover.qml",
    "AdjustmentsPopover.qml",
    "ToolOptionsPopover.qml",
    "BrushLibraryPopover.qml",
    "ColorStudioPopover.qml",
    "LayersDrawer.qml",
    "SelectionBar.qml",
    "TransformBar.qml",
    "PhoneBottomBar.qml",
    "RadialQuickMenu.qml",
    "EyedropperLoupe.qml",
    "GalleryScreen.qml",
    "AnimationTimelineDock.qml",
    "ComicModePill.qml",
    "AnimaCanvasShell.qml",
    "ColorDropOverlay.qml",
    "StatusToast.qml",
    "SetupWizard.qml",
    "DesktopShortcuts.qml",
    "ComicPagesDrawer.qml",
    "ComicDialogueDrawer.qml",
    "PerspectivePopover.qml",
    "DrawerShell.qml",
    "FloatingSurface.qml",
    "ReadingOrderToggle.qml",
}

PRIMITIVE_WRAPPERS = {"CapsuleSlider.qml", "IosSwitch.qml", "PillButton.qml"}


def strip_comments(text: str) -> str:
    text = re.sub(r"//.*", "", text)
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    return text


def iter_blocks(text: str, pattern: str):
    for m in re.finditer(pattern, text, flags=re.M):
        start = m.end() - 1
        depth = 0
        for i in range(start, len(text)):
            ch = text[i]
            if ch == "{":
                depth += 1
            elif ch == "}":
                depth -= 1
                if depth == 0:
                    yield m.group(1), text[m.start(): i + 1], text[: m.start()].count("\n") + 1
                    break


def main() -> int:
    tokens = json.loads(TOKENS_JSON.read_text(encoding="utf-8"))
    canonical_hexes = {
        v.upper(): k for k, v in tokens.get("color", {}).items() if isinstance(v, str) and v.startswith("#")
    }
    manifest_text = MANIFEST_MD.read_text(encoding="utf-8")
    manifest_icons = set(re.findall(r"\|\s*`([a-z0-9-]+)`\s*\|", manifest_text))

    files = sorted(QML_DIR / n for n in ANIMA_QML_NAMES if (QML_DIR / n).exists())
    if PREVIEW_QML.exists():
        files.append(PREVIEW_QML)

    raw_controls: list[str] = []
    canonical_hex_hits: list[str] = []
    foreign_hex_hits: list[str] = []
    missing_icons: list[str] = []
    small_targets: list[str] = []

    hex_re = re.compile(r'["\'](#[0-9A-Fa-f]{6,8})["\']')
    icon_re = re.compile(r'iconName\s*:\s*["\']([a-z0-9-]+)["\']')

    for p in files:
        rel = p.relative_to(ROOT)
        code = strip_comments(p.read_text(encoding="utf-8"))

        # 1. Unstyled raw Button / Slider / Switch
        if p.name not in PRIMITIVE_WRAPPERS:
            for ctrl, body, line_no in iter_blocks(code, r"^\s*(Button|Slider|Switch)\s*\{"):
                has_style = any(k in body for k in ("background:", "indicator:", "handle:"))
                if not has_style:
                    raw_controls.append(f"{rel}:{line_no} unstyled {ctrl}")

        # 2. Hardcoded hex colors (canonical == error, unlisted == warning).
        for m in hex_re.finditer(code):
            hx = m.group(1).upper()
            line_no = code[: m.start()].count("\n") + 1
            if hx in canonical_hexes:
                canonical_hex_hits.append(f"{rel}:{line_no} {hx} -> AnimaTokens.{canonical_hexes[hx]}")
            else:
                foreign_hex_hits.append(f"{rel}:{line_no} {hx} (not in kis-theme-tokens.json)")

        # 3. AnimaIcon iconName missing from icon-manifest.md
        for m in icon_re.finditer(code):
            name = m.group(1)
            if name not in manifest_icons:
                line_no = code[: m.start()].count("\n") + 1
                missing_icons.append(f"{rel}:{line_no} iconName='{name}'")

        # 4. Explicit small hit targets (< 44px) on interactive controls
        if p.name not in PRIMITIVE_WRAPPERS:
            for ctrl, body, line_no in iter_blocks(code, r"^\s*(Button|PillButton)\s*\{"):
                for prop in ("implicitWidth", "implicitHeight"):
                    pm = re.search(rf"\b{prop}\s*:\s*(\d+)\b", body)
                    if pm and int(pm.group(1)) < 44:
                        small_targets.append(f"{rel}:{line_no} {ctrl} {prop}={pm.group(1)} (<44)")

    print("=== krita-anima UI Parity Check ===")
    print(f"Files scanned: {len(files)}")
    print(f"1. Unstyled Button/Slider/Switch : {len(raw_controls)}")
    for item in raw_controls:
        print(f"   - {item}")
    print(f"2. Hardcoded canonical token hex : {len(canonical_hex_hits)}")
    for item in canonical_hex_hits:
        print(f"   - {item}")
    print(f"2b. Hardcoded unlisted hex       : {len(foreign_hex_hits)}")
    for item in foreign_hex_hits:
        print(f"   - {item}")
    print(f"3. Missing icon-manifest entries : {len(missing_icons)}")
    for item in missing_icons:
        print(f"   - {item}")
    print(f"4. Explicit hit target < 44px    : {len(small_targets)}")
    for item in small_targets:
        print(f"   - {item}")

    errors = len(raw_controls) + len(canonical_hex_hits) + len(missing_icons)
    warnings = len(small_targets) + len(foreign_hex_hits)
    print(f"=== Summary: {errors} error(s), {warnings} warning(s) ===")
    return 1 if errors else 0


if __name__ == "__main__":
    sys.exit(main())
