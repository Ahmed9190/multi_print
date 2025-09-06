import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:restaurant_printer/core/constants/app_constants.dart';
import 'package:restaurant_printer/core/exceptions/printing_exceptions.dart';
import 'package:restaurant_printer/core/models/print_job.dart';
import 'package:restaurant_printer/core/services/database_service.dart';
import 'package:restaurant_printer/core/services/platform_service.dart';

class PrintQueueService extends ChangeNotifier {
  final DatabaseService _db;
  final PlatformService _platform;

  final List<PrintJob> _activeQueue = [];
  final List<PrintJob> _completedJobs = [];
  bool _isProcessing = false;

  PrintQueueService(this._db, this._platform) {
    _loadQueueFromDatabase();
  }

  // Load existing jobs from database on startup
  Future<void> _loadQueueFromDatabase() async {
    try {
      final pendingJobs = await _db.getPendingJobs();
      _activeQueue.addAll(pendingJobs);
      notifyListeners();
    } catch (e) {
      // Log error but don't crash the app
      debugPrint('Failed to load print queue from database: $e');
    }
  }

  // CRITICAL: Restaurant invoice submission
  Future<void> submitPrintJob(File file, List<String> printerIPs) async {
    if (printerIPs.isEmpty) {
      throw NoPrintersSelectedException();
    }

    final job = PrintJob(
      id: _generateJobId(),
      fileName: path.basename(file.path),
      filePath: file.path,
      fileType: _detectFileType(file),
      targetPrinterIPs: printerIPs,
      createdAt: DateTime.now(),
      printerStatuses: Map.fromEntries(
        printerIPs.map((ip) => MapEntry(ip, PrintStatus.pending)),
      ),
    );

    // CRITICAL: Persist job BEFORE processing
    await _db.savePrintJob(job);

    // Add to active queue
    _activeQueue.add(job);
    notifyListeners();

    // Start processing if not already running
    if (!_isProcessing) {
      _processQueue();
    }
  }

  // CRITICAL: Multi-printer synchronous printing
  Future<void> _processQueue() async {
    if (_isProcessing || _activeQueue.isEmpty) return;

    _isProcessing = true;
    notifyListeners();

    while (_activeQueue.isNotEmpty) {
      final job = _activeQueue.first;
      await _processJob(job);

      // Remove completed job from active queue
      _activeQueue.removeAt(0);
    }

    _isProcessing = false;
    notifyListeners();
  }

  Future<void> _processJob(PrintJob job) async {
    try {
      // Update job status to printing
      final updatedStatuses = Map<String, PrintStatus>.fromEntries(
        job.targetPrinterIPs.map((ip) => MapEntry(ip, PrintStatus.printing)),
      );

      final printingJob = PrintJob(
        id: job.id,
        fileName: job.fileName,
        filePath: job.filePath,
        fileType: job.fileType,
        targetPrinterIPs: job.targetPrinterIPs,
        createdAt: job.createdAt,
        printerStatuses: updatedStatuses,
        retryCount: job.retryCount,
      );

      await _db.updatePrintJob(printingJob);
      notifyListeners();

      // Execute printing to all printers simultaneously
      final results = await Future.wait(
        job.targetPrinterIPs.map(
          (printerIP) => _printToSinglePrinter(
            printerIP,
            job.filePath,
            job.fileType,
            job.fileName,
          ),
        ),
        eagerError: false, // Continue even if some fail
      );

      // Process results and update job status
      final finalStatuses = <String, PrintStatus>{};
      for (int i = 0; i < job.targetPrinterIPs.length; i++) {
        final printerIP = job.targetPrinterIPs[i];
        finalStatuses[printerIP] = results[i]
            ? PrintStatus.success
            : PrintStatus.failed;
      }

      final completedJob = PrintJob(
        id: job.id,
        fileName: job.fileName,
        filePath: job.filePath,
        fileType: job.fileType,
        targetPrinterIPs: job.targetPrinterIPs,
        createdAt: job.createdAt,
        printerStatuses: finalStatuses,
        retryCount: job.retryCount,
        isCompleted: finalStatuses.values.every(
          (status) => status == PrintStatus.success,
        ),
        lastAttempt: DateTime.now(),
      );

      await _db.updatePrintJob(completedJob);

      if (completedJob.needsRetry) {
        // Schedule retry with exponential backoff
        _scheduleRetry(completedJob);
      } else {
        _completedJobs.add(completedJob);
      }
    } catch (e) {
      // Handle unexpected errors - mark all printers as failed
      final failedJob = PrintJob(
        id: job.id,
        fileName: job.fileName,
        filePath: job.filePath,
        fileType: job.fileType,
        targetPrinterIPs: job.targetPrinterIPs,
        createdAt: job.createdAt,
        printerStatuses: Map.fromEntries(
          job.targetPrinterIPs.map((ip) => MapEntry(ip, PrintStatus.failed)),
        ),
        retryCount: job.retryCount,
        errorMessage: e.toString(),
        lastAttempt: DateTime.now(),
      );

      await _db.updatePrintJob(failedJob);
      _scheduleRetry(failedJob);
    }

    notifyListeners();
  }

  // Platform-specific printing implementation
  Future<bool> _printToSinglePrinter(
    String printerIP,
    String filePath,
    FileType fileType,
    String fileName,
  ) async {
    try {
      return await _platform.printToNetworkPrinter(
        printerIP,
        filePath,
        fileType.name,
        fileName,
      );
    } catch (e) {
      debugPrint('Print failed for $printerIP: $e');
      return false;
    }
  }

  void _scheduleRetry(PrintJob job) {
    if (!job.needsRetry) return;

    final delay = _calculateBackoffDelay(job.retryCount);

    // Use Future.delayed for simple retry scheduling
    Future.delayed(delay, () async {
      final retryJob = job.createRetryJob();
      _activeQueue.add(retryJob);
      await _db.savePrintJob(retryJob);
      notifyListeners();

      if (!_isProcessing) {
        _processQueue();
      }
    });
  }

  Duration _calculateBackoffDelay(int retryCount) {
    // Exponential backoff: 2^retry seconds, max 5 minutes
    final seconds = min(
      pow(AppConstants.retryBackoffBaseSeconds, retryCount).toInt(),
      AppConstants.maxRetryDelaySeconds,
    );
    return Duration(seconds: seconds);
  }

  String _generateJobId() =>
      'job_${DateTime.now().millisecondsSinceEpoch}_${Random().nextInt(1000)}';

  FileType _detectFileType(File file) {
    final extension = path.extension(file.path).toLowerCase();
    if (extension == '.pdf') {
      return FileType.pdf;
    } else if (['.jpg', '.jpeg', '.png'].contains(extension)) {
      return FileType.image;
    } else {
      throw FileProcessingException('Unsupported file type: $extension');
    }
  }

  // Getters for UI
  List<PrintJob> get activeJobs => List.unmodifiable(_activeQueue);
  List<PrintJob> get completedJobs => List.unmodifiable(_completedJobs);
  bool get isProcessing => _isProcessing;
  int get queueSize => _activeQueue.length;

  // Cancel a job
  Future<void> cancelJob(String jobId) async {
    final jobIndex = _activeQueue.indexWhere((job) => job.id == jobId);
    if (jobIndex != -1) {
      final job = _activeQueue[jobIndex];
      // Update job status to cancelled
      final cancelledJob = PrintJob(
        id: job.id,
        fileName: job.fileName,
        filePath: job.filePath,
        fileType: job.fileType,
        targetPrinterIPs: job.targetPrinterIPs,
        createdAt: job.createdAt,
        printerStatuses: Map.fromEntries(
          job.targetPrinterIPs.map((ip) => MapEntry(ip, PrintStatus.failed)),
        ),
        retryCount: job.retryCount,
        isCompleted: true,
        errorMessage: 'Cancelled by user',
        lastAttempt: DateTime.now(),
      );

      await _db.updatePrintJob(cancelledJob);
      _activeQueue.removeAt(jobIndex);
      _completedJobs.add(cancelledJob);
      notifyListeners();
    }
  }
}
