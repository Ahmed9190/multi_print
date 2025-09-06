import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:restaurant_printer/features/file_processing/services/file_receiver_service.dart';

import '../mocks/mocks.mocks.dart';

void main() {
  group('File Processing', () {
    late MockPlatformService mockPlatformService;
    late FileReceiverService fileReceiverService;

    setUp(() {
      mockPlatformService = MockPlatformService();
      fileReceiverService = FileReceiverService(mockPlatformService);
    });

    test('should validate supported file types', () {
      // Test PDF file
      final pdfFile = File('/test/path/invoice.pdf');
      expect(fileReceiverService.isSupportedFileType(pdfFile), isTrue);

      // Test JPG file
      final jpgFile = File('/test/path/image.jpg');
      expect(fileReceiverService.isSupportedFileType(jpgFile), isTrue);

      // Test PNG file
      final pngFile = File('/test/path/image.png');
      expect(fileReceiverService.isSupportedFileType(pngFile), isTrue);

      // Test unsupported file
      final txtFile = File('/test/path/document.txt');
      expect(fileReceiverService.isSupportedFileType(txtFile), isFalse);
    });

    test('should get file metadata', () async {
      // Create a temporary file for testing
      final tempFile = await File('/tmp/test_file.pdf').create();

      // Write some content to the file
      await tempFile.writeAsString('Test content');

      // Get file metadata
      final metadata = await fileReceiverService.getFileMetadata(tempFile);

      // Verify metadata
      expect(metadata['name'], equals('test_file.pdf'));
      expect(metadata['path'], equals(tempFile.path));
      expect(metadata['size'], equals(12)); // "Test content" is 12 bytes
      expect(metadata['extension'], equals('.pdf'));

      // Clean up
      await tempFile.delete();
    });

    test('should handle file receiving errors gracefully', () async {
      // Mock platform service to throw an exception
      when(
        mockPlatformService.handleAndroidFileShare(),
      ).thenThrow(Exception('File sharing error'));

      // Verify that the exception is handled properly
      expect(
        () => fileReceiverService.receiveFile(),
        throwsA(isA<Exception>()),
      );
    });
  });
}
