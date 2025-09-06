# Restaurant Multi-Printer Utility

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

A reliable multi-printer invoice printing system for restaurants built with Flutter and the Provider pattern. Automatically prints files received via HTTP (Windows) or share intent (Android).

## Features

- **Multi-Printer Support**: Send print jobs to multiple network printers simultaneously
- **Reliable Printing**: Zero data loss with persistent job queue and automatic retry
- **Network Discovery**: Automatically discover network printers
- **File Processing**: Supports PDF and image files (JPG, PNG)
- **Error Handling**: Comprehensive error handling with user-friendly messages
- **Cross-Platform**: Works on both Windows and Android
- **Background Processing**: Continue printing even when the app is in the background
- **Automatic Printing**: Automatically prints files received via HTTP (Windows) or share intent (Android)
- **No Manual Intervention**: Fully automatic workflow once printers are configured

## Automatic Printing

### Windows (HTTP Server)
The application automatically starts an HTTP server on port 8080 when launched. 
Send print files to `http://[device-ip]:8080/upload` to automatically print them.

### Android (Share Intent)
The application appears in the Android share menu. Simply share any PDF or image file 
to automatically print it without opening the app.

## Documentation

- [User Guide](docs/user_guide.md) - Detailed instructions for using the application
- [API Documentation](docs/api.md) - Technical API reference
- [Architecture Documentation](docs/architecture.md) - System architecture and design decisions
- [Implementation Summary](docs/implementation_summary.md) - Summary of the development process
- [Project Structure](docs/project_structure.md) - Detailed project directory structure

## Development

### Prerequisites

- Flutter 3.24 or later
- Dart 3.8.1 or later
- Android Studio or Visual Studio Code
- Windows development environment for Windows builds

### Building from Source

1. Clone the repository:
   ```
   git clone https://github.com/your-username/restaurant-printer.git
   ```

2. Install dependencies:
   ```
   flutter pub get
   ```

3. Build for Windows:
   ```
   flutter build windows
   ```

4. Build for Android:
   ```
   flutter build apk
   ```

## Testing Automatic Printing

### Windows Testing
1. Start the application on Windows
2. Use curl or any HTTP client to send a file:
   ```
   curl -X POST -F "file=@test.pdf" http://localhost:8080/upload
   ```

### Android Testing
1. Install the APK on an Android device
2. Open any app that can share files (e.g., Files app, Email app)
3. Select a PDF or image file
4. Tap the share button
5. Select "Restaurant Printer" from the share menu
6. The file will be automatically printed to all configured printers

## Production Deployment

### Windows Deployment
1. Build the Windows application:
   ```
   flutter build windows
   ```
2. Distribute the contents of `build/windows/x64/runner/Release/`
3. The application will automatically start the HTTP server on launch

### Android Deployment
1. Build the Android APK:
   ```
   flutter build apk
   ```
2. Install the APK on target devices
3. Configure printers in the application
4. The application will appear in the Android share menu automatically

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support, please open an issue on the GitHub repository or contact the development team.