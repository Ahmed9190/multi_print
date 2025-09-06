import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_printer/core/models/print_job.dart';

void main() {
  group('PrintJob', () {
    test('should correctly identify when all printers are successful', () {
      final job = PrintJob(
        id: 'test-job-1',
        fileName: 'test.pdf',
        filePath: '/path/to/test.pdf',
        fileType: FileType.pdf,
        targetPrinterIPs: ['192.168.1.100', '192.168.1.101'],
        createdAt: DateTime.now(),
        printerStatuses: {
          '192.168.1.100': PrintStatus.success,
          '192.168.1.101': PrintStatus.success,
        },
      );

      expect(job.allPrintersSuccessful, isTrue);
    });

    test('should correctly identify when there are failures', () {
      final job = PrintJob(
        id: 'test-job-2',
        fileName: 'test.pdf',
        filePath: '/path/to/test.pdf',
        fileType: FileType.pdf,
        targetPrinterIPs: ['192.168.1.100', '192.168.1.101'],
        createdAt: DateTime.now(),
        printerStatuses: {
          '192.168.1.100': PrintStatus.success,
          '192.168.1.101': PrintStatus.failed,
        },
      );

      expect(job.hasFailures, isTrue);
      expect(job.allPrintersSuccessful, isFalse);
    });

    test('should correctly identify when retry is needed', () {
      final job = PrintJob(
        id: 'test-job-3',
        fileName: 'test.pdf',
        filePath: '/path/to/test.pdf',
        fileType: FileType.pdf,
        targetPrinterIPs: ['192.168.1.100', '192.168.1.101'],
        createdAt: DateTime.now(),
        printerStatuses: {
          '192.168.1.100': PrintStatus.success,
          '192.168.1.101': PrintStatus.failed,
        },
        retryCount: 2,
      );

      expect(job.needsRetry, isTrue);
    });

    test('should correctly identify when retry is not needed', () {
      final job = PrintJob(
        id: 'test-job-4',
        fileName: 'test.pdf',
        filePath: '/path/to/test.pdf',
        fileType: FileType.pdf,
        targetPrinterIPs: ['192.168.1.100', '192.168.1.101'],
        createdAt: DateTime.now(),
        printerStatuses: {
          '192.168.1.100': PrintStatus.success,
          '192.168.1.101': PrintStatus.success,
        },
        isCompleted: true,
      );

      expect(job.needsRetry, isFalse);
    });

    test('should correctly create retry job', () {
      final originalJob = PrintJob(
        id: 'test-job-5',
        fileName: 'test.pdf',
        filePath: '/path/to/test.pdf',
        fileType: FileType.pdf,
        targetPrinterIPs: ['192.168.1.100', '192.168.1.101'],
        createdAt: DateTime.now(),
        printerStatuses: {
          '192.168.1.100': PrintStatus.success,
          '192.168.1.101': PrintStatus.failed,
        },
        retryCount: 2,
      );

      final retryJob = originalJob.createRetryJob();

      expect(retryJob.id, equals(originalJob.id));
      expect(retryJob.fileName, equals(originalJob.fileName));
      expect(retryJob.filePath, equals(originalJob.filePath));
      expect(retryJob.fileType, equals(originalJob.fileType));
      expect(
        retryJob.targetPrinterIPs,
        equals(['192.168.1.101']),
      ); // Only failed printer
      expect(retryJob.retryCount, equals(3)); // Incremented retry count
      expect(
        retryJob.printerStatuses['192.168.1.101'],
        equals(PrintStatus.pending),
      );
    });

    test('should correctly serialize and deserialize to JSON', () {
      final originalJob = PrintJob(
        id: 'test-job-6',
        fileName: 'test.pdf',
        filePath: '/path/to/test.pdf',
        fileType: FileType.pdf,
        targetPrinterIPs: ['192.168.1.100', '192.168.1.101'],
        createdAt: DateTime(2023, 1, 1),
        printerStatuses: {
          '192.168.1.100': PrintStatus.success,
          '192.168.1.101': PrintStatus.failed,
        },
        retryCount: 1,
        lastAttempt: DateTime(2023, 1, 1, 12, 0, 0),
        isCompleted: false,
        errorMessage: 'Test error',
      );

      final json = originalJob.toJson();
      final deserializedJob = PrintJob.fromJson(json);

      expect(deserializedJob.id, equals(originalJob.id));
      expect(deserializedJob.fileName, equals(originalJob.fileName));
      expect(deserializedJob.filePath, equals(originalJob.filePath));
      expect(deserializedJob.fileType, equals(originalJob.fileType));
      expect(
        deserializedJob.targetPrinterIPs,
        equals(originalJob.targetPrinterIPs),
      );
      expect(deserializedJob.createdAt, equals(originalJob.createdAt));
      expect(
        deserializedJob.printerStatuses['192.168.1.100'],
        equals(originalJob.printerStatuses['192.168.1.100']),
      );
      expect(
        deserializedJob.printerStatuses['192.168.1.101'],
        equals(originalJob.printerStatuses['192.168.1.101']),
      );
      expect(deserializedJob.retryCount, equals(originalJob.retryCount));
      expect(deserializedJob.lastAttempt, equals(originalJob.lastAttempt));
      expect(deserializedJob.isCompleted, equals(originalJob.isCompleted));
      expect(deserializedJob.errorMessage, equals(originalJob.errorMessage));
    });
  });
}
