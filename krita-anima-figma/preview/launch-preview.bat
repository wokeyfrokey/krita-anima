@echo off
rem SPDX-License-Identifier: GPL-3.0-or-later
rem One-click zero-compile desktop preview launcher for Krita Anima (Windows).
setlocal enabledelayedexpansion

set "QML6_EXE="

rem 1) Check PATH for qml6.exe.
where qml6.exe >nul 2>nul
if not errorlevel 1 (
    for /f "delims=" %%I in ('where qml6.exe') do (
        if not defined QML6_EXE set "QML6_EXE=%%I"
    )
)

rem 2) Fall back to standard Qt installs: C:\Qt\<version>\msvc2022_64\bin\qml6.exe
if not defined QML6_EXE (
    for /d %%D in ("C:\Qt\*") do (
        if exist "%%D\msvc2022_64\bin\qml6.exe" set "QML6_EXE=%%D\msvc2022_64\bin\qml6.exe"
    )
)

if defined QML6_EXE (
    echo Launching Krita Anima Preview with: !QML6_EXE!
    "!QML6_EXE!" -I "%~dp0." "%~dp0MockLauncher.qml"
    rem Delayed expansion required: %errorlevel% here would freeze at parse time (before qml6 exits).
    endlocal & exit /b !errorlevel!
)

echo ERROR: qml6.exe was not found on your PATH or in C:\Qt\*\msvc2022_64\bin\qml6.exe.
echo.
echo Install Qt 6 QML tools (no Visual Studio or C++ compiling required), then
echo double-click this script again:
echo.
echo     pip install aqtinstall
echo     aqt install-qt windows desktop 6.8.0 win64_msvc2022_64 -O C:\Qt
echo.
pause
endlocal
exit /b 1
