@echo off
REM Arabic Fonts Auto-Setup Script for Windows
REM This script provides instructions for downloading fonts

setlocal enabledelayedexpansion

echo ================================
echo Arabic Fonts Setup Script
echo ================================
echo.

set FONTS_DIR=assets\fonts

if not exist "%FONTS_DIR%" (
    echo Error: %FONTS_DIR% directory not found!
    echo Please run this script from the Flutter project root directory.
    pause
    exit /b 1
)

echo Fonts directory found: %FONTS_DIR%
echo.
echo ================================
echo Font Download Instructions
echo ================================
echo.
echo Please download the following fonts from Google Fonts:
echo.
echo 1. Cairo Font:
echo    URL: https://fonts.google.com/download?family=Cairo
echo.
echo 2. Poppins Font:
echo    URL: https://fonts.google.com/download?family=Poppins
echo.
echo After downloading:
echo.
echo Step 1: Extract the ZIP files
echo Step 2: Copy all .ttf files to: %FONTS_DIR%
echo.
echo Expected files to copy:
echo   - Cairo-Regular.ttf
echo   - Cairo-Bold.ttf
echo   - Cairo-SemiBold.ttf
echo   - Poppins-Regular.ttf
echo   - Poppins-Bold.ttf
echo.
echo Step 3: Run the following commands:
echo   flutter pub get
echo   flutter run
echo.
echo ================================
echo Setup Complete!
echo ================================
echo.
pause
