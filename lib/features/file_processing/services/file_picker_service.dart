import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:restaurant_printer/core/exceptions/printing_exceptions.dart';

class FilePickerService {
  /// Picks a file using the system file picker
  Future<File?> pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
      );
      
      if (result != null && result.files.single.path != null) {
        return File(result.files.single.path!);
      }
      return null;
    } catch (e) {
      throw FileShareException('Failed to pick file: $e');
    }
  }
  
  /// Picks multiple files using the system file picker
  Future<List<File>?> pickMultipleFiles() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
        allowMultiple: true,
      );
      
      if (result != null) {
        return result.files
            .where((file) => file.path != null)
            .map((file) => File(file.path!))
            .toList();
      }
      return null;
    } catch (e) {
      throw FileShareException('Failed to pick files: $e');
    }
  }
}