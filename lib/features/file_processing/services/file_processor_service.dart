import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:image/image.dart' as img;
import 'package:restaurant_printer/core/models/file_type.dart';
import 'package:restaurant_printer/core/exceptions/printing_exceptions.dart';

class FileProcessorService {
  
  // Process file for printing (convert to appropriate format if needed)
  Future<ProcessedFile> processFile(File file) async {
    try {
      final extension = file.path.split('.').last.toLowerCase();
      
      switch (extension) {
        case 'pdf':
          return await _processPdfFile(file);
        case 'jpg':
        case 'jpeg':
        case 'png':
          return await _processImageFile(file);
        default:
          throw FileProcessingException('Unsupported file type: $extension');
      }
    } catch (e) {
      if (e is FileProcessingException) {
        rethrow;
      }
      throw FileProcessingException('Failed to process file: $e');
    }
  }

  // Process PDF file
  Future<ProcessedFile> _processPdfFile(File file) async {
    try {
      // For PDF files, we typically send them directly to the printer
      // but we might need to validate or optimize them
      final bytes = await file.readAsBytes();
      
      return ProcessedFile(
        originalFile: file,
        processedBytes: bytes,
        fileType: FileType.pdf,
        pages: 1, // Simplified - in a real implementation, we'd count actual pages
      );
    } catch (e) {
      throw FileProcessingException('Failed to process PDF file: $e');
    }
  }

  // Process image file
  Future<ProcessedFile> _processImageFile(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final image = img.decodeImage(bytes);
      
      if (image == null) {
        throw FileProcessingException('Failed to decode image');
      }
      
      // Convert image to PDF for consistent printing
      final pdf = pw.Document();
      
      final pdfImage = pw.MemoryImage(
        img.encodeJpg(image),
      );
      
      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.roll57,
          build: (pw.Context context) {
            return pw.Center(
              child: pw.Image(pdfImage),
            );
          },
        ),
      );
      
      final pdfBytes = await pdf.save();
      
      return ProcessedFile(
        originalFile: file,
        processedBytes: pdfBytes,
        fileType: FileType.pdf, // Converted to PDF
        pages: 1,
      );
    } catch (e) {
      throw FileProcessingException('Failed to process image file: $e');
    }
  }

  // Validate file before processing
  Future<bool> validateFile(File file) async {
    try {
      // Check if file exists
      if (!await file.exists()) {
        return false;
      }
      
      // Check file size (implement reasonable limits)
      final stat = await file.stat();
      if (stat.size > 50 * 1024 * 1024) { // 50MB limit
        throw FileProcessingException('File too large: ${stat.size} bytes');
      }
      
      // Check file extension
      final extension = file.path.split('.').last.toLowerCase();
      const supportedExtensions = ['pdf', 'jpg', 'jpeg', 'png'];
      
      if (!supportedExtensions.contains(extension)) {
        throw FileProcessingException('Unsupported file type: $extension');
      }
      
      return true;
    } catch (e) {
      if (e is FileProcessingException) {
        rethrow;
      }
      return false;
    }
  }
}

class ProcessedFile {
  final File originalFile;
  final Uint8List processedBytes;
  final FileType fileType;
  final int pages;

  ProcessedFile({
    required this.originalFile,
    required this.processedBytes,
    required this.fileType,
    required this.pages,
  });
}