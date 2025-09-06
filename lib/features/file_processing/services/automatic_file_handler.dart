import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:restaurant_printer/core/services/platform_service.dart';
import 'package:restaurant_printer/core/exceptions/printing_exceptions.dart';
import 'package:restaurant_printer/features/file_processing/services/file_receiver_service.dart';
import 'package:restaurant_printer/features/file_processing/services/file_processor_service.dart';
import 'package:restaurant_printer/features/print_queue/services/print_queue_service.dart';
import 'package:restaurant_printer/features/printer_management/providers/printer_provider.dart';
import 'package:provider/provider.dart';

class AutomaticFileHandler {
  final PlatformService _platformService;
  final FileReceiverService _fileReceiverService;
  final FileProcessorService _fileProcessorService;
  final PrintQueueService _printQueueService;
  final PrinterProvider _printerProvider;
  
  Timer? _pollingTimer;
  bool _isHandlingFile = false;

  AutomaticFileHandler({
    required PlatformService platformService,
    required FileReceiverService fileReceiverService,
    required FileProcessorService fileProcessorService,
    required PrintQueueService printQueueService,
    required PrinterProvider printerProvider,
  })  : _platformService = platformService,
        _fileReceiverService = fileReceiverService,
        _fileProcessorService = fileProcessorService,
        _printQueueService = printQueueService,
        _printerProvider = printerProvider;

  /// Start automatic file handling
  void startAutomaticHandling() {
    // For Android, check for shared files periodically
    // For Windows, the HTTP server will handle incoming files
    _pollingTimer = Timer.periodic(const Duration(seconds: 2), (_) {
      _checkForIncomingFiles();
    });
  }

  /// Stop automatic file handling
  void stopAutomaticHandling() {
    _pollingTimer?.cancel();
  }

  /// Check for incoming files from various sources
  Future<void> _checkForIncomingFiles() async {
    if (_isHandlingFile) return;
    
    try {
      _isHandlingFile = true;
      
      // Check for Android shared files
      final sharedFile = await _platformService.handleAndroidFileShare();
      if (sharedFile != null) {
        await _processIncomingFile(sharedFile);
        return;
      }
      
      // For Windows, HTTP server would handle files directly
      // This would be implemented in the platform-specific code
    } catch (e) {
      debugPrint('Error checking for incoming files: $e');
    } finally {
      _isHandlingFile = false;
    }
  }

  /// Process an incoming file automatically
  Future<void> _processIncomingFile(File file) async {
    try {
      // Validate file type
      if (!_fileReceiverService.isSupportedFileType(file)) {
        throw FileProcessingException('Unsupported file type: ${file.path}');
      }

      // Save file to app directory
      final savedFile = await _fileReceiverService.saveReceivedFile(file);
      
      // Validate file
      final isValid = await _fileProcessorService.validateFile(savedFile);
      if (!isValid) {
        throw FileProcessingException('Invalid file: ${savedFile.path}');
      }

      // Process file (convert to appropriate format if needed)
      final processedFile = await _fileProcessorService.processFile(savedFile);
      
      // Get selected printers for automatic printing
      final selectedPrinters = _printerProvider.selectedPrinters;
      if (selectedPrinters.isEmpty) {
        throw NoPrintersSelectedException();
      }
      
      // Get printer IPs
      final printerIPs = selectedPrinters.map((printer) => printer.ipAddress).toList();
      
      // Submit print job automatically
      await _printQueueService.submitPrintJob(savedFile, printerIPs);
      
      debugPrint('Automatically submitted print job for file: ${savedFile.path}');
    } catch (e) {
      debugPrint('Failed to automatically process incoming file: $e');
      // Log error but don't crash the app
    }
  }

  /// Handle HTTP file reception (for Windows)
  Future<void> handleHttpFileReception(Map<String, dynamic> fileData) async {
    try {
      // This would be called when the HTTP server receives a file
      // The actual implementation would depend on the platform-specific HTTP server
      
      // For now, we'll simulate receiving a file
      final fileName = fileData['fileName'] as String;
      final fileBytes = fileData['fileData'] as List<int>;
      
      // Save file temporarily
      final tempDir = await Directory.systemTemp.createTemp('http_upload_');
      final tempFile = File('${tempDir.path}/$fileName');
      await tempFile.writeAsBytes(fileBytes);
      
      // Process automatically
      await _processIncomingFile(tempFile);
      
      // Clean up temp directory
      await tempDir.delete(recursive: true);
    } catch (e) {
      debugPrint('Failed to handle HTTP file reception: $e');
    }
  }
}