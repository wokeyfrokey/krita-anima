@echo off
rem krita-anima one-shot verification loop (G1-G4 + git status).
rem Run from the repo root:  krita-anima-figma\scripts\check-all.cmd
rem Windows note: uses `python` (python.org build); bare `python3` is the
rem broken Store stub. G3 is invoked through the explicit Git Bash path.

cd /d "%~dp0..\..\\"
set PY=python
set GITBASH=C:\Program Files\Git\bin\bash.exe

echo === G1 token-sync ===
%PY% krita-anima-figma\scripts\sync-figma-tokens.py --check
if errorlevel 1 (echo G1 FAILED & exit /b 1)

echo === G2 UI parity ===
%PY% krita-anima-figma\scripts\check-ui-parity.py
if errorlevel 1 (echo G2 FAILED & exit /b 1)

echo === G3 upstream boundary ===
"%GITBASH%" krita-anima-figma/scripts/upstream-check.sh
if errorlevel 1 (echo G3 FAILED & exit /b 1)

echo === G4 facade contract ===
%PY% krita-anima-figma\scripts\check-facade-contract.py
if errorlevel 1 (echo G4 FAILED & exit /b 1)

echo === git status ===
git status --short

echo ALL GATES PASSED (G1-G4)
exit /b 0
