# krita-anima — Agent Operating Contract

Project-specific rules for every agent session in this repo. They complement
(without replacing) the user-level global rules.

## Extending UI & Tokens (Future Changes)

- **Token Sync Rule:** Never edit `AnimaTokens.qml` directly or hardcode
  hex/radius literals in `qmlmodules/components/qml/*.qml`. `AnimaTokens.qml`
  and `qmldir` are **generated** artifacts. Update
  `krita-anima-figma/tokens/kis-theme-tokens.json` — the single source of
  truth — then run `sync-figma-tokens.py`, and verify with `--check` and
  `check-ui-parity.py`. If a new Figma variable has no JSON entry yet, add it
  to the JSON first; never inline the value in QML.
- **3-Step Control Contract:** Every new interactive control must define
  identical property/method/signal names across (1) the target `*.qml` file
  (null-safe `property var <x>Facade: null` binding),
  (2) `krita-anima-figma/preview/MockData.qml`, and (3) the matching
  `qmlmodules/components/Kis*Facade.{h,cpp}` (`Q_PROPERTY` / `Q_INVOKABLE` /
  signals with the same names and types) inside the
  `if (QT_MAJOR_VERSION STREQUAL "6")` block of
  `qmlmodules/components/CMakeLists.txt`. New facade names also need an entry
  in `FACADE_TO_CLASS` inside `krita-anima-figma/scripts/check-facade-contract.py`.

## Figma design-session sync (2 steps, in order)

Figma variable edits do **not** auto-propagate. After any design session:

1. **Diff first (read-only).** Pull `figma.get_variable_defs` for the touched
   nodes and compare against
   `krita-anima-figma/tokens/kis-theme-tokens.json`. Figma `#RRGGBBAA` must be
   converted to QML/JSON `#AARRGGBB` before comparing. Report the diff table;
   change nothing until the deltas are approved.
2. **Regenerate and verify.** Apply approved edits only to the JSON, then:

   ```powershell
   # Windows: use `python` (python.org 3.14); bare `python3` is the broken
   # Store stub. In Git Bash the shim maps python3 -> python.
   python krita-anima-figma/scripts/sync-figma-tokens.py
   python krita-anima-figma/scripts/sync-figma-tokens.py --check
   python krita-anima-figma/scripts/check-ui-parity.py
   python krita-anima-figma/scripts/check-facade-contract.py
   ```

## Verification gates (all must exit 0)

**One command (run from the repo root after any Figma tweak or QML change):**

```powershell
krita-anima-figma\scripts\check-all.cmd   # G1 + G2 + G3 + G4 + git status, fail-fast
```

Equivalent individual gates:

| Gate | Command | Catches |
|---|---|---|
| G1 token-sync | `sync-figma-tokens.py --check` | hand-edited / stale `AnimaTokens.qml`, `qmldir` drift |
| G2 UI parity | `check-ui-parity.py` | unstyled controls, hardcoded canonical hex (**error**) & unlisted hex (**warn**), missing icon-manifest rows, sub-44px hit targets |
| G3 boundary | `"C:\Program Files\Git\bin\bash.exe" krita-anima-figma/scripts/upstream-check.sh` | Qt 6 gating violations, Widgets leakage, real `figd_` tokens |
| G4 contract | `check-facade-contract.py` | QML facades missing MockData mirrors (error), C++ facades outside the Qt 6 block (error), unwired facades (warning → `specs-krita-anima/TESTING.md`) |

G2 and G4 share the `ANIMA_QML_NAMES` scan set (27 Anima components);
**both lists must stay identical** — adding a 29th Anima component means
updating both scripts in the same commit (`AnimaTokens.qml` itself is
excluded by design: it is the generated hex source).

Never trust bare `bash` on Windows PATH (possible broken WSL stub); invoke
Git Bash explicitly. Multimodal Figma calls (get_design_context, get_screenshot) and local Qt 6.8 preview screenshots are allowed for UI parity, redesign, and structural QML refactoring. Scope Figma calls to small component nodes first.

## Zero-compile preview

`krita-anima-figma\preview\auto-preview.bat` (or
`C:\Qt\6.8.0\msvc2022_64\bin\qml.exe -style Basic -I krita-anima-figma\preview <file>`
with `QT_QPA_PLATFORM=offscreen` for headless probes). Mock-only probe files
go to the temp dir and are **never committed**.
