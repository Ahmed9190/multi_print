#!/bin/bash
# Restaurant Multi-Printer Utility Deployment Script for Android

echo "Restaurant Multi-Printer Utility - Android Deployment"
echo "======================================================"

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

# Build Android application
echo "Building Android application..."
flutter build apk --release

if [ $? -ne 0 ]; then
    echo "Error: Build failed"
    exit 1
fi

# Copy build artifacts
echo "Copying build artifacts..."
cp build/app/outputs/flutter-apk/app-release.apk build/restaurant-printer-android-$VERSION.apk

echo ""
echo "Build completed successfully!"
echo "APK location: build/app/outputs/flutter-apk/app-release.apk"
echo "Renamed APK location: build/restaurant-printer-android-$VERSION.apk"
echo ""

echo "To install the APK on a device:"
echo "adb install build/restaurant-printer-android-$VERSION.apk"
echo ""