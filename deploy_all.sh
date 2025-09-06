#!/bin/bash
# Restaurant Multi-Printer Utility Deployment Script

echo "Restaurant Multi-Printer Utility - Deployment"
echo "============================================="

# Check if Flutter is installed
if ! command -v flutter &> /dev/null
then
    echo "Error: Flutter is not installed or not in PATH"
    echo "Please install Flutter and try again"
    exit 1
fi

echo "Checking Flutter installation..."
flutter --version

# Check if we're in the correct directory
if [ ! -f "pubspec.yaml" ]; then
    echo "Error: pubspec.yaml not found"
    echo "Please run this script from the project root directory"
    exit 1
fi

# Get version from pubspec.yaml
VERSION=$(grep "version:" pubspec.yaml | cut -d ':' -f 2 | tr -d ' ')
echo "Building version $VERSION"

# Create build directory
echo "Creating build directory..."
mkdir -p build

# Clean previous builds
echo "Cleaning previous builds..."
flutter clean
flutter pub get

# Build for all platforms
echo "Building for all platforms..."

# Build Windows application
echo "Building Windows application..."
flutter build windows --release

if [ $? -eq 0 ]; then
    echo "Windows build completed successfully!"
    # Copy build artifacts
    echo "Copying Windows build artifacts..."
    cp -r build/windows/x64/runner/Release build/restaurant-printer-windows-$VERSION
    echo "Windows build location: build/restaurant-printer-windows-$VERSION"
else
    echo "Warning: Windows build failed or Windows is not supported on this system"
fi

# Build Android application
echo "Building Android application..."
flutter build apk --release

if [ $? -eq 0 ]; then
    echo "Android build completed successfully!"
    # Copy build artifacts
    echo "Copying Android build artifacts..."
    cp build/app/outputs/flutter-apk/app-release.apk build/restaurant-printer-android-$VERSION.apk
    echo "Android APK location: build/restaurant-printer-android-$VERSION.apk"
else
    echo "Warning: Android build failed or Android is not supported on this system"
fi

echo ""
echo "Deployment process completed!"
echo "Check the build directory for output files."
echo ""