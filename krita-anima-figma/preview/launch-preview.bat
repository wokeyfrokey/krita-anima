@echo off
rem SPDX-License-Identifier: GPL-3.0-or-later
rem Passive one-click desktop preview launcher for Krita Anima (Windows).
rem Never installs anything; use auto-preview.bat for the self-installing flow.
setlocal enabledelayedexpansion

set "QML_EXE="

rem 1) Check PATH (Qt 6 name qml.exe first, then legacy qml6.exe).
where qml.exe >nul 2>nul
if not errorlevel 1 (
    for /f "delims=" %%I in ('where qml.exe') do (
        if not defined QML_EXE set "QML_EXE=%%I"
    )
)
if not defined QML_EXE (
    where qml6.exe >nul 2>nul
    if not errorlevel 1 (
        for /f "delims=" %%I in ('where qml6.exe') do (
            if not defined QML_EXE set "QML_EXE=%%I"
        )
    )
)

rem 2) Fall back to standard Qt installs: C:\Qt\<version>\msvc2022_64\bin
if not defined QML_EXE (
    for /d %%D in ("C:\Qt\*") do (
        if exist "%%D\msvc2022_64\bin\qml.exe" set "QML_EXE=%%D\msvc2022_64\bin\qml.exe"
        if not defined QML_EXE if exist "%%D\msvc2022_64\bin\qml6.exe" set "QML_EXE=%%D\msvc2022_64\bin\qml6.exe"
    )
)

if defined QML_EXE (
    echo Launching Krita Anima Preview with: !QML_EXE!
    set "QT_QUICK_CONTROLS_STYLE=Basic"
    "!QML_EXE!" -style Basic -I "%~dp0." "%~dp0MockLauncher.qml"
    rem Delayed expansion required: %errorlevel% here would freeze at parse time (before qml exits).
    endlocal & exit /b !errorlevel!
)

echo ERROR: qml.exe / qml6.exe was not found on your PATH or under C:\Qt\*\msvc2022_64\bin.
echo.
echo Run krita-anima-figma\preview\auto-preview.bat once to install Qt 6 automatically,
echo or install Qt 6 QML tools manually (no Visual Studio or C++ compiling required):
echo.
echo     pip install aqtinstall
echo     aqt install-qt windows desktop 6.8.0 win64_msvc2022_64 -O C:\Qt
echo.
pause
endlocal
exit /b 1
