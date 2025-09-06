import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:restaurant_printer/core/utils/error_handler.dart';

import 'package:restaurant_printer/features/file_processing/services/file_processor_service.dart';
import 'package:restaurant_printer/features/file_processing/services/file_receiver_service.dart';
import 'package:restaurant_printer/features/file_processing/services/file_picker_service.dart';

class FileProvider extends ChangeNotifier {
  final FileProcessorService _processorService;
  final FilePickerService _pickerService;

  File? _currentFile;
  ProcessedFile? _processedFile;
  bool _isProcessing = false;
  String? _errorMessage;

  FileProvider(FileReceiverService receiverService, this._processorService)
      : _pickerService = FilePickerService();

  // Getters
  File? get currentFile => _currentFile;
  ProcessedFile? get processedFile => _processedFile;
  bool get isProcessing => _isProcessing;
  String? get errorMessage => _errorMessage;
  bool get hasFile => _currentFile != null;

  // Receive file from platform (using file picker)
  Future<void> receiveFile() async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final file = await _pickerService.pickFile();
      if (file != null) {
        _currentFile = file;

        // Validate file
        final isValid = await _processorService.validateFile(file);
        if (!isValid) {
          _errorMessage = 'Invalid or unsupported file';
          _currentFile = null;
        }
      } else {
        _errorMessage = 'No file selected';
      }
    } catch (e) {
      _errorMessage = ErrorHandler.getFriendlyErrorMessage(e as Exception);
      // Log the actual error for debugging
      ErrorHandler.logError(e as Exception, StackTrace.current);
      _currentFile = null;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // Process current file
  Future<void> processFile() async {
    if (_currentFile == null) {
      _errorMessage = 'No file to process';
      notifyListeners();
      return;
    }

    _isProcessing = true;
    _errorMessage = null;
    _processedFile = null;
    notifyListeners();

    try {
      _processedFile = await _processorService.processFile(_currentFile!);
    } catch (e) {
      _errorMessage = ErrorHandler.getFriendlyErrorMessage(e as Exception);
      // Log the actual error for debugging
      ErrorHandler.logError(e as Exception, StackTrace.current);
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // Load file from path
  Future<void> loadFile(String filePath) async {
    _isProcessing = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final file = File(filePath);
      final isValid = await _processorService.validateFile(file);

      if (isValid) {
        _currentFile = file;
      } else {
        _errorMessage = 'Invalid or unsupported file';
      }
    } catch (e) {
      _errorMessage = ErrorHandler.getFriendlyErrorMessage(e as Exception);
      // Log the actual error for debugging
      ErrorHandler.logError(e as Exception, StackTrace.current);
      _currentFile = null;
    } finally {
      _isProcessing = false;
      notifyListeners();
    }
  }

  // Clear current file
  void clearFile() {
    _currentFile = null;
    _processedFile = null;
    _errorMessage = null;
    notifyListeners();
  }
}
