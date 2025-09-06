import 'package:flutter/foundation.dart';
import 'package:restaurant_printer/core/services/platform_service.dart';
import 'package:restaurant_printer/core/services/database_service.dart';
import 'package:restaurant_printer/core/models/printer_config.dart';
import 'package:restaurant_printer/features/printer_management/models/network_printer.dart';
import 'package:restaurant_printer/core/exceptions/printing_exceptions.dart';

class PrinterDiscoveryService {
  final PlatformService _platformService;
  final DatabaseService _databaseService;
  bool _isDiscovering = false;

  PrinterDiscoveryService(this._platformService, this._databaseService);

  bool get isDiscovering => _isDiscovering;

  // Discover network printers
  Future<List<NetworkPrinter>> discoverNetworkPrinters() async {
    if (_isDiscovering) {
      throw PrinterDiscoveryException('Discovery already in progress');
    }

    _isDiscovering = true;
    
    try {
      final discoveredPrinters = await _platformService.discoverNetworkPrinters();
      
      // Update database with discovered printers
      for (final printer in discoveredPrinters) {
        // Check if printer already exists in database
        final existingPrinter = await _getPrinterByIP(printer.ipAddress);
        
        if (existingPrinter != null) {
          // Update existing printer
          final updatedPrinter = existingPrinter.copyWith(
            name: printer.name,
            model: printer.model,
            port: printer.port,
          );
          await _databaseService.updatePrinterConfig(updatedPrinter);
        } else {
          // Add new printer
          final newPrinter = PrinterConfig(
            id: printer.id.isEmpty ? _generatePrinterId() : printer.id,
            name: printer.name,
            ipAddress: printer.ipAddress,
            port: printer.port,
            model: printer.model,
            isEnabled: true,
            createdAt: DateTime.now(),
            lastUsed: null,
          );
          await _databaseService.savePrinterConfig(newPrinter);
        }
      }
      
      return discoveredPrinters;
    } catch (e) {
      if (e is PrinterDiscoveryException) {
        rethrow;
      }
      throw PrinterDiscoveryException('Failed to discover printers: $e');
    } finally {
      _isDiscovering = false;
    }
  }

  // Get printer configuration by IP address
  Future<PrinterConfig?> _getPrinterByIP(String ipAddress) async {
    try {
      final allPrinters = await _databaseService.getAllPrinterConfigs();
      return allPrinters.firstWhere(
        (printer) => printer.ipAddress == ipAddress,
        orElse: () => PrinterConfig(
          id: '',
          name: '',
          ipAddress: '',
          model: '',
          createdAt: DateTime.now(),
        ),
      );
    } catch (e) {
      return null;
    }
  }

  // Test printer connectivity
  Future<bool> testPrinterConnectivity(String printerIP) async {
    try {
      return await _platformService.isPrinterReachable(printerIP);
    } catch (e) {
      debugPrint('Failed to test printer connectivity for $printerIP: $e');
      return false;
    }
  }

  // Get all discovered printers from database
  Future<List<PrinterConfig>> getDiscoveredPrinters() async {
    try {
      return await _databaseService.getAllPrinterConfigs();
    } catch (e) {
      throw PrinterDiscoveryException('Failed to get discovered printers: $e');
    }
  }

  // Get active printers (enabled and reachable)
  Future<List<PrinterConfig>> getActivePrinters() async {
    try {
      final allPrinters = await _databaseService.getActivePrinterConfigs();
      
      // Test connectivity for each printer
      final activePrinters = <PrinterConfig>[];
      
      for (final printer in allPrinters) {
        final isReachable = await testPrinterConnectivity(printer.ipAddress);
        
        if (isReachable) {
          activePrinters.add(printer);
          
          // Update last used timestamp
          final updatedPrinter = printer.copyWith(
            lastUsed: DateTime.now(),
          );
          await _databaseService.updatePrinterConfig(updatedPrinter);
        }
      }
      
      return activePrinters;
    } catch (e) {
      throw PrinterDiscoveryException('Failed to get active printers: $e');
    }
  }

  // Add a manual printer configuration
  Future<void> addManualPrinter(PrinterConfig printer) async {
    try {
      await _databaseService.savePrinterConfig(printer);
    } catch (e) {
      throw PrinterDiscoveryException('Failed to add manual printer: $e');
    }
  }

  // Update printer configuration
  Future<void> updatePrinter(PrinterConfig printer) async {
    try {
      await _databaseService.updatePrinterConfig(printer);
    } catch (e) {
      throw PrinterDiscoveryException('Failed to update printer: $e');
    }
  }

  // Remove printer configuration
  Future<void> removePrinter(String printerId) async {
    try {
      await _databaseService.deletePrinterConfig(printerId);
    } catch (e) {
      throw PrinterDiscoveryException('Failed to remove printer: $e');
    }
  }

  // Generate unique printer ID
  String _generatePrinterId() {
    return 'printer_${DateTime.now().millisecondsSinceEpoch}';
  }
}