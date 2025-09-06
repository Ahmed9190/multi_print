import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:restaurant_printer/main.dart' as app;
import '../helpers/test_helpers.dart' as test_helpers;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import '../helpers/test_database_helper.dart' as test_db;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  
  // Set up test environment
  setUpAll(() async {
    // Initialize test path provider
    test_helpers.setupTestPathProvider();
    
    // Initialize database for testing
    test_db.setupTestDatabase();
    
    // Ensure the path provider is properly initialized
    final tempDir = await PathProviderPlatform.instance.getTemporaryPath();
    print('Temporary directory for tests: $tempDir');
  });
  
  tearDownAll(() {
    // Clean up any test resources if needed
  });

  group('Restaurant Printing Workflow', () {
    testWidgets('complete invoice printing flow', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // 1. Configure printers
      await tester.tap(find.byKey(Key('config_printers')));
      await tester.pumpAndSettle();

      // Select kitchen printer
      await tester.tap(find.byKey(Key('printer_192.168.1.100')));

      // Select receipt printer
      await tester.tap(find.byKey(Key('printer_192.168.1.101')));

      await tester.tap(find.byKey(Key('save_config')));
      await tester.pumpAndSettle();

      // 2. Simulate file receipt (mock platform channel)
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'restaurant_printer/platform',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('receiveFile', {
            'filePath': '/mock/invoice.pdf',
            'fileName': 'invoice.pdf',
            'fileType': 'pdf',
          }),
        ),
        (data) {},
      );

      await tester.pumpAndSettle(Duration(seconds: 5));

      // 3. Verify printing started
      expect(find.text('Printing to 2 printers'), findsOneWidget);

      // 4. Wait for completion
      await tester.pumpAndSettle(Duration(seconds: 10));

      // 5. Verify success
      expect(find.text('Print job completed successfully'), findsOneWidget);
    });

    testWidgets('handles printer failure with retry', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Mock printer failure scenario
      await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
        'restaurant_printer/printing',
        const StandardMethodCodec().encodeMethodCall(
          MethodCall('simulateFailure', {
            'printerIP': '192.168.1.100',
            'failureType': 'network_timeout',
          }),
        ),
        (data) {},
      );

      // Submit print job
      await _submitTestPrintJob(tester);

      // Verify failure detected
      expect(find.text('1 printer failed'), findsOneWidget);

      // Verify retry scheduled
      expect(find.text('Retrying in'), findsOneWidget);

      // Wait for retry
      await tester.pumpAndSettle(Duration(seconds: 5));

      // Verify eventual success
      expect(find.text('All printers successful'), findsOneWidget);
    });
  });
}

Future<void> _submitTestPrintJob(WidgetTester tester) async {
  await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
    'restaurant_printer/platform',
    const StandardMethodCodec().encodeMethodCall(
      MethodCall('receiveFile', {
        'filePath': '/test/invoice.pdf',
        'fileName': 'test_invoice.pdf',
        'fileType': 'pdf',
      }),
    ),
    (data) {},
  );
}
