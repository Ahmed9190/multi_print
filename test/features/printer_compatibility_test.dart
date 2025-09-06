import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:restaurant_printer/features/printer_management/models/network_printer.dart';
import 'package:restaurant_printer/features/printer_management/services/printer_discovery_service.dart';

import '../mocks/mocks.mocks.dart';

void main() {
  group('Printer Compatibility', () {
    late MockPlatformService mockPlatformService;
    late MockDatabaseService mockDatabaseService;
    late PrinterDiscoveryService printerDiscoveryService;

    setUp(() {
      mockPlatformService = MockPlatformService();
      mockDatabaseService = MockDatabaseService();
      printerDiscoveryService = PrinterDiscoveryService(
        mockPlatformService,
        mockDatabaseService,
      );
    });

    test('should discover network printers', () async {
      // Mock the platform service to return a list of discovered printers
      when(mockPlatformService.discoverNetworkPrinters()).thenAnswer(
        (_) async => [
          NetworkPrinter(
            id: 'printer1',
            name: 'Kitchen Printer',
            ipAddress: '192.168.1.100',
            port: 9100,
            model: 'EPSON TM-T88V',
            protocol: 'TCP',
            isReachable: true,
            discoveredAt: DateTime.now(),
          ),
          NetworkPrinter(
            id: 'printer2',
            name: 'Receipt Printer',
            ipAddress: '192.168.1.101',
            port: 9100,
            model: 'STAR TSP100',
            protocol: 'TCP',
            isReachable: true,
            discoveredAt: DateTime.now(),
          ),
        ],
      );

      // Mock database operations
      when(
        mockDatabaseService.getAllPrinterConfigs(),
      ).thenAnswer((_) async => []);

      when(
        mockDatabaseService.savePrinterConfig(any),
      ).thenAnswer((_) async => {});

      when(
        mockDatabaseService.updatePrinterConfig(any),
      ).thenAnswer((_) async => {});

      // Run the discovery
      final discoveredPrinters = await printerDiscoveryService
          .discoverNetworkPrinters();

      // Verify the results
      expect(discoveredPrinters, isNotEmpty);
      expect(discoveredPrinters.length, equals(2));
      expect(discoveredPrinters[0].name, equals('Kitchen Printer'));
      expect(discoveredPrinters[1].name, equals('Receipt Printer'));
    });

    test('should test printer connectivity', () async {
      // Mock the platform service to return true for connectivity test
      when(
        mockPlatformService.isPrinterReachable('192.168.1.100'),
      ).thenAnswer((_) async => true);

      // Test connectivity
      final isReachable = await printerDiscoveryService.testPrinterConnectivity(
        '192.168.1.100',
      );

      // Verify the result
      expect(isReachable, isTrue);
    });

    test('should handle printer discovery errors gracefully', () async {
      // Mock the platform service to throw an exception
      when(
        mockPlatformService.discoverNetworkPrinters(),
      ).thenThrow(Exception('Network error'));

      // Verify that the exception is handled properly
      expect(
        () => printerDiscoveryService.discoverNetworkPrinters(),
        throwsA(isA<Exception>()),
      );
    });
  });
}
