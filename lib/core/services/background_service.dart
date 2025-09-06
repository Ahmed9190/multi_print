import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:restaurant_printer/core/constants/app_constants.dart';
import 'package:restaurant_printer/core/models/print_job.dart';
import 'package:restaurant_printer/core/services/database_service.dart';
import 'package:restaurant_printer/core/services/platform_service.dart';
import 'package:restaurant_printer/features/print_queue/services/print_queue_service.dart';
import 'package:workmanager/workmanager.dart';

class BackgroundService {
  final DatabaseService _db;
  final PrintQueueService _printQueue;
  final PlatformService _platform;
  Timer? _retryTimer;
  Timer? _fileCheckTimer;

  BackgroundService(this._db, this._printQueue, this._platform);

  // Start background recovery for retrying failed jobs
  void startBackgroundRecovery() {
    // Cancel any existing timer
    _retryTimer?.cancel();
    _fileCheckTimer?.cancel();

    // Set up a periodic timer to check for failed jobs
    _retryTimer = Timer.periodic(const Duration(minutes: 1), (_) async {
      await _processFailedJobs();
    });

    // Set up a timer to check for incoming files (especially for Android)
    _fileCheckTimer = Timer.periodic(const Duration(seconds: 5), (_) async {
      // This would check for any platform-specific incoming files
      // Implementation would depend on the platform
    });
  }

  // Process failed jobs that need retrying
  Future<void> _processFailedJobs() async {
    try {
      final failedJobs = await _db.getFailedJobs();

      for (final job in failedJobs) {
        if (job.needsRetry) {
          await _retryJob(job);
        }
      }
    } catch (e) {
      debugPrint('Error processing failed jobs in background: $e');
    }
  }

  // Schedule a specific job for retry
  Future<void> _retryJob(PrintJob job) async {
    try {
      final retryJob = job.createRetryJob();

      // Save the retry job to database
      await _db.savePrintJob(retryJob);

      // Add to print queue for processing
      // Note: We can't directly access the print queue service here,
      // so we'll need to handle this through the main app
    } catch (e) {
      debugPrint('Error scheduling retry for job ${job.id}: $e');
    }
  }

  // Calculate backoff delay for retry attempts
  Duration _calculateBackoffDelay(int retryCount) {
    // Exponential backoff: 2^retry seconds, max 5 minutes
    final seconds = min(
      pow(AppConstants.retryBackoffBaseSeconds, retryCount).toInt(),
      AppConstants.maxRetryDelaySeconds,
    );
    return Duration(seconds: seconds);
  }

  // Start HTTP server for Windows file receiving
  Future<void> startWindowsHttpServer(
    Function(Map<String, dynamic>) onFileReceived,
  ) async {
    try {
      // Start HTTP server with callback for file notifications
      await _platform.startWindowsHttpServerWithCallback(onFileReceived);
      debugPrint('Windows HTTP server started successfully with callback');
    } catch (e) {
      debugPrint('Failed to start Windows HTTP server: $e');
    }
  }

  // Initialize background task processing
  static Future<void> initialize() async {
    // Initialize work manager for background tasks
    try {
      await Workmanager().initialize(callbackDispatcher, isInDebugMode: false);
    } catch (e) {
      debugPrint('Failed to initialize work manager: $e');
    }
  }

  // Schedule background task for periodic retry processing
  static Future<void> scheduleBackgroundRetryTask() async {
    try {
      await Workmanager().registerPeriodicTask(
        "retry-task-id",
        AppConstants.backgroundRetryTask,
        frequency: const Duration(minutes: 15),
        constraints: Constraints(networkType: NetworkType.notRequired),
      );
    } catch (e) {
      debugPrint('Failed to schedule background retry task: $e');
    }
  }

  // Dispose of background service resources
  void dispose() {
    _retryTimer?.cancel();
    _fileCheckTimer?.cancel();
  }
}

// Callback dispatcher for background tasks
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    switch (task) {
      case AppConstants.backgroundRetryTask:
        // Handle background retry task
        // This would typically involve initializing services and processing failed jobs
        debugPrint("Background retry task executed");
        return Future.value(true);
      default:
        debugPrint("Unknown task: $task");
        return Future.value(false);
    }
  });
}
