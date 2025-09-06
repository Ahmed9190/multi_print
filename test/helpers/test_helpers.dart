import 'dart:async';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

class TestPathProvider extends PathProviderPlatform {
  @override
  Future<String> getTemporaryPath() async {
    final tempDir = Directory.systemTemp.createTempSync('restaurant_printer_test');
    return tempDir.path;
  }

  @override
  Future<String> getApplicationDocumentsPath() async {
    final tempDir = Directory.systemTemp.createTempSync('restaurant_printer_docs');
    return tempDir.path;
  }

  @override
  Future<String> getApplicationSupportPath() async {
    final tempDir = Directory.systemTemp.createTempSync('restaurant_printer_support');
    return tempDir.path;
  }
}

void setupTestPathProvider() {
  // Initialize test bindings
  TestWidgetsFlutterBinding.ensureInitialized();
  
  // Set up mock method channel for path_provider
  const MethodChannel channel = MethodChannel('plugins.flutter.io/path_provider');
  
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockMethodCallHandler(channel, (MethodCall methodCall) async {
    switch (methodCall.method) {
      case 'getTemporaryDirectory':
        final tempDir = await Directory.systemTemp.createTemp('restaurant_printer_test');
        return tempDir.path;
      case 'getApplicationDocumentsDirectory':
        final tempDir = await Directory.systemTemp.createTemp('restaurant_printer_docs');
        return tempDir.path;
      case 'getApplicationSupportDirectory':
        final tempDir = await Directory.systemTemp.createTemp('restaurant_printer_support');
        return tempDir.path;
      default:
        return null;
    }
  });
  
  // Set the test implementation
  PathProviderPlatform.instance = TestPathProvider();
}
