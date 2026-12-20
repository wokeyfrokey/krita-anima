# Release Checklist — `v1.0.0.0.0`

## Pre-Release Gates (Must All Be Green)
- [ ] `fix/engine-build-blockers` compiles cleanly on Desktop Qt 6 (`-DQT_MAJOR_VERSION=6`).
- [ ] All runtime software tests in `specs-krita-anima/COMPILE_AND_TEST.md` (§6) pass.
- [ ] Static gates G1–G4 all exit `0`[cite: 4].
- [ ] `git status --short` is clean; zero secrets (`figd_`), zero keystores, zero competitor app names[cite: 2].
- [ ] Optional: Android `arm64-v8a` debug APK builds and launches on hardware[cite: 2].

## Merge, Tag & Push Commands
Run from the main local `krita-anima` checkout (not `sunny-squid`):

```bash
# 1. Verify gates on the release branch
python3 krita-anima-figma/scripts/sync-figma-tokens.py --check
python3 krita-anima-figma/scripts/check-ui-parity.py
"C:\Program Files\Git\bin\bash.exe" krita-anima-figma/scripts/upstream-check.sh
python3 krita-anima-figma/scripts/check-facade-contract.py

# 2. Merge into main
git checkout main
git pull origin main
git merge --no-ff fix/engine-build-blockers -m "release(v1.0.0.0.0): first compiled Qt 6 Anima shell and wired core facades"

# 3. Tag and push
git tag -a v1.0.0.0.0 -m "Release v1.0.0.0.0 — Krita Anima Qt 6 Shell & Wired Core Facades"
git push -u origin main v1.0.0.0.0
```

## Release Notes Template

```markdown
## Krita Anima `v1.0.0.0.0`
- Meta-only `AnimaHostController` bridge in `libs/ui/` (eliminates `kritaui ↔ kritaqmlcomponents` export cycle).
- Core Illustration Mode facades wired to Krita host APIs (`KUndo2Stack`, `KoToolManager`, `KisNodeModel`, `KisResourceModel`, `KisActionManager`).
- Qt 6 Android JNI guards completed and `qt5AndroidDir` fallback removed.
- Full `AnimaGlass` QML shell with `>= 44dp` touch targets and verified 36-config smoke matrix (Phone/Narrow/Tablet/Desktop × `0.75–1.5×` × 3 modes).
```
