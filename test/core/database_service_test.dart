// ignore_for_file: invalid_use_of_protected_member

import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_printer/core/models/print_job.dart';
import 'package:restaurant_printer/core/models/printer_config.dart';
import 'package:restaurant_printer/core/services/database_service.dart';

import '../mocks/mocks.mocks.dart';

void main() {
  group('Database Service', () {
    late MockDatabase mockDatabase;
    late DatabaseService databaseService;

    setUp(() {
      mockDatabase = MockDatabase();
      databaseService = DatabaseService();
    });

    test('should save print job correctly', () async {
      // Create a test print job
      final printJob = PrintJob(
        id: 'test-job-1',
        fileName: 'invoice.pdf',
        filePath: '/path/to/invoice.pdf',
        fileType: FileType.pdf,
        targetPrinterIPs: ['192.168.1.100', '192.168.1.101'],
        createdAt: DateTime.now(),
        printerStatuses: {
          '192.168.1.100': PrintStatus.pending,
          '192.168.1.101': PrintStatus.pending,
        },
      );

      // Test that the job can be converted to map and back
      final jobMap = databaseService.jobToMap(printJob);
      final reconstructedJob = databaseService.mapToJob(jobMap);

      // Verify that the reconstructed job matches the original
      expect(reconstructedJob.id, equals(printJob.id));
      expect(reconstructedJob.fileName, equals(printJob.fileName));
      expect(reconstructedJob.filePath, equals(printJob.filePath));
      expect(reconstructedJob.fileType, equals(printJob.fileType));
      expect(
        reconstructedJob.targetPrinterIPs,
        equals(printJob.targetPrinterIPs),
      );
      expect(reconstructedJob.createdAt, equals(printJob.createdAt));
      expect(reconstructedJob.retryCount, equals(printJob.retryCount));
      expect(reconstructedJob.isCompleted, equals(printJob.isCompleted));
    });

    test('should save printer configuration correctly', () async {
      // Create a test printer configuration
      final printerConfig = PrinterConfig(
        id: 'printer-1',
        name: 'Kitchen Printer',
        ipAddress: '192.168.1.100',
        port: 9100,
        model: 'EPSON TM-T88V',
        isEnabled: true,
        createdAt: DateTime.now(),
        lastUsed: DateTime.now(),
      );

      // Test that the printer can be converted to map and back
      final printerMap = databaseService.printerToMap(printerConfig);
      final reconstructedPrinter = databaseService.mapToPrinter(printerMap);

      // Verify that the reconstructed printer matches the original
      expect(reconstructedPrinter.id, equals(printerConfig.id));
      expect(reconstructedPrinter.name, equals(printerConfig.name));
      expect(reconstructedPrinter.ipAddress, equals(printerConfig.ipAddress));
      expect(reconstructedPrinter.port, equals(printerConfig.port));
      expect(reconstructedPrinter.model, equals(printerConfig.model));
      expect(reconstructedPrinter.isEnabled, equals(printerConfig.isEnabled));
      expect(reconstructedPrinter.createdAt, equals(printerConfig.createdAt));
    });

    test('should handle database errors gracefully', () {
      // TODO: Add tests for database error handling
      // This would require mocking the database operations to throw exceptions
    });
  });
}
