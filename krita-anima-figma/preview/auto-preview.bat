@echo off
setlocal enabledelayedexpansion

set "SCRIPT_DIR=%~dp0"
rem Strip trailing backslash: a path ending in \" would swallow the closing quote.
if "%SCRIPT_DIR:~-1%"=="\" set "SCRIPT_DIR=%SCRIPT_DIR:~0,-1%"
set "QT_DIR=C:\Qt"
set "QT_VER=6.8.0"
set "QT_ARCH=win64_msvc2022_64"
rem Official installer layout is <ver>\msvc2022_64\bin; aqtinstall extracts <ver>\win64_msvc2022_64\bin.
set "QT_BIN=%QT_DIR%\%QT_VER%\msvc2022_64\bin"
set "QT_BIN_AQT=%QT_DIR%\%QT_VER%\%QT_ARCH%\bin"

rem Qt 6 ships the QML viewer as qml.exe; qml6.exe only exists on Qt 5 / some distros.
set "QML_EXE=%QT_BIN%\qml.exe"
if exist "%QML_EXE%" goto :launch
set "QML_EXE=%QT_BIN_AQT%\qml.exe"
if exist "%QML_EXE%" goto :launch
set "QML_EXE=%QT_BIN%\qml6.exe"
if exist "%QML_EXE%" goto :launch
set "QML_EXE=%QT_BIN_AQT%\qml6.exe"
if exist "%QML_EXE%" goto :launch

where qml.exe >nul 2>&1
if %errorlevel% equ 0 (
    for /f "delims=" %%I in ('where qml.exe') do (
        set "QML_EXE=%%I"
        goto :launch
    )
)
where qml6.exe >nul 2>&1
if %errorlevel% equ 0 (
    for /f "delims=" %%I in ('where qml6.exe') do (
        set "QML_EXE=%%I"
        goto :launch
    )
)

echo [1/2] Installing aqtinstall...
python -m pip install --upgrade aqtinstall
if %errorlevel% neq 0 (
    echo ERROR: Python or pip failed. Make sure Python is installed and on PATH.
    pause
    exit /b 1
)

echo [2/2] Downloading Qt %QT_VER% - %QT_ARCH% to %QT_DIR%...
python -m aqt install-qt windows desktop %QT_VER% %QT_ARCH% -O "%QT_DIR%"
if %errorlevel% neq 0 (
    echo ERROR: Qt download failed. Check your internet connection and try again.
    pause
    exit /b 1
)

set "QML_EXE=%QT_BIN%\qml.exe"
if not exist "%QML_EXE%" set "QML_EXE=%QT_BIN%\qml6.exe"
if not exist "%QML_EXE%" set "QML_EXE=%QT_BIN_AQT%\qml.exe"
if not exist "%QML_EXE%" set "QML_EXE=%QT_BIN_AQT%\qml6.exe"

:launch
if not exist "%QML_EXE%" (
    echo ERROR: Qt installed but no qml.exe was found in %QT_BIN% or %QT_BIN_AQT%
    pause
    exit /b 1
)
echo Launching Krita Anima Preview with: %QML_EXE%
set "QT_QUICK_CONTROLS_STYLE=Basic"
"%QML_EXE%" -style Basic -I "%SCRIPT_DIR%" "%SCRIPT_DIR%\MockLauncher.qml"
set "RC=%errorlevel%"
if %RC% neq 0 pause
endlocal & exit /b %RC%
