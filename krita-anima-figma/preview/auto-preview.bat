@echo off
setlocal enabledelayedexpansion

set "SCRIPT_DIR=%~dp0"
set "QT_DIR=C:\Qt"
set "QT_VER=6.8.0"
set "QT_ARCH=win64_msvc2022_64"
set "QML6_EXE=%QT_DIR%\%QT_VER%\msvc2022_64\bin\qml6.exe"

if not exist "%QML6_EXE%" (
    where qml6.exe >nul 2>&1
    if !errorlevel! equ 0 (
        for /f "delims=" %%I in ('where qml6.exe') do (
            set "QML6_EXE=%%I"
            goto :launch
        )
    )

    echo [1/2] Installing aqtinstall...
    python -m pip install --upgrade aqtinstall
    if !errorlevel! neq 0 (
        echo ERROR: Python was not found. Install Python from python.org and re-run this file.
        pause
        exit /b 1
    )

    echo [2/2] Downloading Qt %QT_VER% (%QT_ARCH%) to %QT_DIR%...
    python -m aqt install-qt windows desktop %QT_VER% %QT_ARCH% -O "%QT_DIR%"
    if !errorlevel! neq 0 (
        echo ERROR: Qt download failed. Check your internet connection and re-run.
        pause
        exit /b 1
    )
)

:launch
echo Launching Krita Anima Preview...
"%QML6_EXE%" -I "%SCRIPT_DIR%" "%SCRIPT_DIR%MockLauncher.qml"
set "RC=!errorlevel!"
if !RC! neq 0 pause
endlocal & exit /b %RC%
