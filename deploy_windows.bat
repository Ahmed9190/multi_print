@echo off
:: Restaurant Multi-Printer Utility Deployment Script for Windows

echo Restaurant Multi-Printer Utility - Windows Deployment
echo ======================================================

:: Check if Flutter is installed
where flutter >nul 2>&1
if %errorlevel% neq 0 (
    echo Error: Flutter is not installed or not in PATH
    echo Please install Flutter and try again
    pause
    exit /b 1
)

echo Checking Flutter installation...
flutter --version

:: Check if we're in the correct directory
if not exist "pubspec.yaml" (
    echo Error: pubspec.yaml not found
    echo Please run this script from the project root directory
    pause
    exit /b 1
)

:: Get version from pubspec.yaml
for /f "tokens=2" %%i in ('findstr "version:" pubspec.yaml') do set VERSION=%%i
echo Building version %VERSION%

:: Create build directory
echo Creating build directory...
if not exist "build" mkdir build

:: Clean previous builds
echo Cleaning previous builds...
flutter clean
flutter pub get

:: Build Windows application
echo Building Windows application...
flutter build windows --release

if %errorlevel% neq 0 (
    echo Error: Build failed
    pause
    exit /b 1
)

:: Copy build artifacts
echo Copying build artifacts...
xcopy /s /e /y "build\windows\x64\runner\Release" "build\restaurant-printer-windows-%VERSION%"

:: Create installer directory
echo Creating installer...
if not exist "build\installer" mkdir "build\installer"

:: Copy files for installer
xcopy /s /e /y "build\restaurant-printer-windows-%VERSION%" "build\installer\"

echo.
echo Build completed successfully!
echo Windows executable location: build\windows\x64\runner\Release
echo Packaged build location: build\restaurant-printer-windows-%VERSION%
echo.
echo To create an installer, you can use Inno Setup or similar tool with the files in build\installer
echo.

pause