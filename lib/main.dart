import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_printer/features/print_queue/services/print_queue_service.dart';

import 'app.dart';
import 'core/services/background_service.dart';
import 'core/services/database_service.dart';
import 'core/services/platform_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize core services
  final databaseService = DatabaseService();
  await databaseService.initialize();

  final platformService = PlatformService();
  final printQueueService = PrintQueueService(databaseService, platformService);
  final backgroundService = BackgroundService(
    databaseService,
    printQueueService,
    platformService,
  );

  // Start background recovery
  backgroundService.startBackgroundRecovery();

  // Start platform-specific services
  if (defaultTargetPlatform == TargetPlatform.windows) {
    try {
      // Start HTTP server for Windows file receiving with callback
      await backgroundService.startWindowsHttpServer((fileData) {
        // Handle received file - this would be processed automatically
        debugPrint('Received file via HTTP: ${fileData['fileName']}');
      });
      debugPrint('Windows HTTP server started successfully');
    } catch (e) {
      debugPrint('Failed to start Windows HTTP server: $e');
    }
  }

  runApp(
    RestaurantPrinterApp(
      databaseService: databaseService,
      platformService: platformService,
      backgroundService: backgroundService,
      printQueueService: printQueueService,
    ),
  );
}
