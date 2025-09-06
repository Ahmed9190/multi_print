# Project Structure

## Overview
This document describes the complete project structure of the Restaurant Multi-Printer Utility.

## Directory Structure
```
restaurant_printer/
├── android/                    # Android-specific configuration and code
├── assets/                     # Application assets (images, etc.)
├── docs/                       # Documentation files
│   ├── api.md                  # API documentation
│   ├── architecture.md         # Architecture documentation
│   ├── implementation_summary.md # Implementation summary
│   └── user_guide.md           # User guide
├── ios/                        # iOS-specific configuration and code
├── lib/                        # Main Flutter application code
│   ├── app.dart                # Main application widget
│   ├── main.dart               # Application entry point
│   ├── core/                   # Core infrastructure components
│   │   ├── constants/          # Application constants
│   │   ├── exceptions/         # Custom exception classes
│   │   ├── models/             # Core data models
│   │   │   ├── file_type.dart
│   │   │   ├── job_status.dart
│   │   │   ├── print_job.dart
│   │   │   └── printer_config.dart
│   │   └── services/           # Core services
│   │       ├── background_service.dart
│   │       ├── database_service.dart
│   │       └── platform_service.dart
│   ├── features/               # Feature modules
│   │   ├── file_processing/    # File processing functionality
│   │   │   ├── models/
│   │   │   │   └── file_metadata.dart
│   │   │   ├── providers/
│   │   │   │   └── file_provider.dart
│   │   │   ├── screens/
│   │   │   │   └── file_status_screen.dart
│   │   │   └── services/
│   │   │       ├── file_processor_service.dart
│   │   │       └── file_receiver_service.dart
│   │   ├── print_queue/        # Print queue management
│   │   │   ├── models/
│   │   │   │   └── queue_item.dart
│   │   │   ├── providers/
│   │   │   │   └── queue_provider.dart
│   │   │   ├── screens/
│   │   │   │   └── print_queue_screen.dart
│   │   │   └── services/
│   │   │       └── print_queue_service.dart
│   │   └── printer_management/ # Printer management functionality
│   │       ├── models/
│   │       │   └── network_printer.dart
│   │       ├── providers/
│   │       │   └── printer_provider.dart
│   │       ├── screens/
│   │       │   └── printer_config_screen.dart
│   │       └── services/
│   │           ├── printer_communication_service.dart
│   │           └── printer_discovery_service.dart
│   ├── screens/                # Top-level screens
│   │   ├── file_status_screen.dart
│   │   ├── home_screen.dart
│   │   ├── print_queue_screen.dart
│   │   └── printer_config_screen.dart
│   └── shared/                 # Shared components
│       ├── utils/
│       │   ├── error_handler.dart
│       │   ├── file_utils.dart
│       │   └── network_utils.dart
│       └── widgets/
│           ├── error_display.dart
│           └── status_indicator.dart
├── linux/                      # Linux-specific configuration and code
├── macos/                      # macOS-specific configuration and code
├── native/                     # Native platform implementations
│   ├── android/
│   │   ├── printing/
│   │   │   └── AndroidPrinter.kt
│   │   └── sharing/
│   │       └── FileReceiver.kt
│   └── windows/
│       ├── file_server/
│       │   └── http_server.cpp
│       └── printing/
│           ├── network_discovery.cpp
│           └── windows_printer.cpp
├── test/                       # Test files
│   ├── core/                   # Core component tests
│   │   └── models/
│   │       └── print_job_test.dart
│   ├── features/               # Feature module tests
│   ├── integration_test/       # Integration tests
│   │   └── restaurant_workflow_test.dart
│   └── mocks/                  # Mock objects for testing
├── web/                        # Web-specific configuration and code
├── windows/                    # Windows-specific configuration and code
├── .gitignore                  # Git ignore file
├── CHANGELOG.md                # Project changelog
├── LICENSE                     # License file
├── QWEN.md                     # Architecture guide
├── README.md                   # Main README file
├── deploy_all.sh               # Combined deployment script
├── deploy_android.sh           # Android deployment script
├── deploy_windows.bat          # Windows deployment script
├── multi_print.iml             # IntelliJ IDEA project file
├── plan.md                     # Implementation plan
├── pubspec.lock                # Dependency lock file
└── pubspec.yaml                # Project configuration and dependencies
```

## Key Directories Explained

### lib/
The main source code directory containing all Dart code for the Flutter application.

#### lib/core/
Contains core infrastructure components that are used throughout the application:
- **constants/**: Application-wide constants like database names, port numbers, etc.
- **exceptions/**: Custom exception classes for different error types
- **models/**: Core data models that are used across multiple features
- **services/**: Core services like database access, platform integration, and background processing

#### lib/features/
Contains feature modules, each organized with a consistent structure:
- **models/**: Feature-specific data models
- **providers/**: State management providers for the feature
- **screens/**: UI screens related to the feature
- **services/**: Business logic services for the feature

#### lib/screens/
Contains top-level screens that may combine multiple features.

#### lib/shared/
Contains reusable components that can be used across different parts of the application:
- **utils/**: Utility functions and helper classes
- **widgets/**: Reusable UI widgets

### native/
Contains platform-specific native code implementations:
- **android/**: Kotlin code for Android platform features
- **windows/**: C++ code for Windows platform features

### test/
Contains all test files organized to mirror the source code structure:
- **core/**: Tests for core components
- **features/**: Tests for feature modules
- **integration_test/**: End-to-end integration tests
- **mocks/**: Mock objects used in tests

### docs/
Contains comprehensive documentation for the project:
- **api.md**: Detailed API documentation
- **architecture.md**: System architecture documentation
- **implementation_summary.md**: Summary of the implementation process
- **user_guide.md**: Instructions for end users

## Build and Deployment Scripts
- **deploy_all.sh**: Combined deployment script for all platforms
- **deploy_android.sh**: Android-specific deployment script
- **deploy_windows.bat**: Windows-specific deployment script

## Configuration Files
- **pubspec.yaml**: Project configuration including dependencies
- **pubspec.lock**: Locked dependency versions
- **.gitignore**: Files and directories to exclude from version control
- **multi_print.iml**: IntelliJ IDEA project configuration
- **plan.md**: Original implementation plan
- **QWEN.md**: Architecture guide and development protocol
- **README.md**: Main project documentation
- **LICENSE**: Project license
- **CHANGELOG.md**: Version history and changes

This structure follows Flutter best practices while maintaining the specific requirements of the restaurant printing system architecture.