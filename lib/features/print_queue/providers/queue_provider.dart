import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:restaurant_printer/core/models/print_job.dart';
import 'package:restaurant_printer/core/utils/error_handler.dart';

import 'package:restaurant_printer/features/print_queue/services/print_queue_service.dart';

class QueueProvider extends ChangeNotifier {
  final PrintQueueService _queueService;

  QueueProvider(this._queueService);

  // Getters
  List<PrintJob> get activeJobs => _queueService.activeJobs;
  List<PrintJob> get completedJobs => _queueService.completedJobs;
  bool get isProcessing => _queueService.isProcessing;
  int get queueSize => _queueService.queueSize;

  // Submit print job
  Future<void> submitPrintJob(File file, List<String> printerIPs) async {
    try {
      await _queueService.submitPrintJob(file, printerIPs);
      notifyListeners();
    } catch (e) {
      // Log the actual error for debugging
      ErrorHandler.logError(e as Exception, StackTrace.current);
      rethrow;
    }
  }

  // Cancel print job
  Future<void> cancelJob(String jobId) async {
    try {
      await _queueService.cancelJob(jobId);
      notifyListeners();
    } catch (e) {
      // Log the actual error for debugging
      ErrorHandler.logError(e as Exception, StackTrace.current);
      rethrow;
    }
  }

  // Refresh queue status
  void refresh() {
    notifyListeners();
  }
}
