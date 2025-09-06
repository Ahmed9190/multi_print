import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:restaurant_printer/core/services/platform_service.dart';
import 'package:restaurant_printer/core/exceptions/printing_exceptions.dart';

class FileReceiverService {
  final PlatformService _platformService;
  
  FileReceiverService(this._platformService);

  // Handle incoming files from platform-specific sources
  Future<File?> receiveFile() async {
    try {
      // Try to get file from platform sharing (Android)
      final sharedFile = await _platformService.handleAndroidFileShare();
      if (sharedFile != null) {
        return sharedFile;
      }
      
      // For Windows, we would have an HTTP server running
      // The file would be received through HTTP requests
      // This would be handled by the HTTP server implementation
      
      return null;
    } catch (e) {
      debugPrint('Failed to receive file: $e');
      throw FileShareException('Failed to receive file: $e');
    }
  }

  // Save received file to app's documents directory
  Future<File> saveReceivedFile(File sourceFile, {String? customName}) async {
    try {
      final appDir = await getApplicationDocumentsDirectory();
      final fileName = customName ?? path.basename(sourceFile.path);
      final savedFile = File('${appDir.path}/received_files/$fileName');
      
      // Create directory if it doesn't exist
      await savedFile.parent.create(recursive: true);
      
      // Copy file to app directory
      return await sourceFile.copy(savedFile.path);
    } catch (e) {
      throw FileProcessingException('Failed to save received file: $e');
    }
  }

  // Validate if file is supported for printing
  bool isSupportedFileType(File file) {
    final extension = path.extension(file.path).toLowerCase();
    const supportedExtensions = ['.pdf', '.jpg', '.jpeg', '.png'];
    return supportedExtensions.contains(extension);
  }

  // Get file metadata
  Future<Map<String, dynamic>> getFileMetadata(File file) async {
    try {
      final stat = await file.stat();
      return {
        'name': path.basename(file.path),
        'path': file.path,
        'size': stat.size,
        'modified': stat.modified,
        'extension': path.extension(file.path).toLowerCase(),
      };
    } catch (e) {
      throw FileProcessingException('Failed to get file metadata: $e');
    }
  }
}