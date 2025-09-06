import 'package:flutter/foundation.dart';
import 'package:restaurant_printer/features/printer_management/services/printer_discovery_service.dart';
import 'package:restaurant_printer/features/printer_management/models/network_printer.dart';
import 'package:restaurant_printer/core/models/printer_config.dart';
import 'package:restaurant_printer/core/utils/error_handler.dart';

class PrinterProvider extends ChangeNotifier {
  final PrinterDiscoveryService _discoveryService;
  
  List<PrinterConfig> _availablePrinters = [];
  List<PrinterConfig> _selectedPrinters = [];
  bool _isDiscovering = false;
  String? _errorMessage;

  PrinterProvider(this._discoveryService);

  // Getters
  List<PrinterConfig> get availablePrinters => List.unmodifiable(_availablePrinters);
  List<PrinterConfig> get selectedPrinters => List.unmodifiable(_selectedPrinters);
  bool get isDiscovering => _isDiscovering;
  String? get errorMessage => _errorMessage;
  int get selectedPrintersCount => _selectedPrinters.length;

  // Discover network printers
  Future<void> discoverPrinters() async {
    if (_isDiscovering) return;

    _isDiscovering = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final discoveredPrinters = await _discoveryService.discoverNetworkPrinters();
      
      // Convert NetworkPrinter to PrinterConfig for storage
      _availablePrinters = discoveredPrinters.map((networkPrinter) {
        return PrinterConfig(
          id: networkPrinter.id,
          name: networkPrinter.name,
          ipAddress: networkPrinter.ipAddress,
          port: networkPrinter.port,
          model: networkPrinter.model,
          isEnabled: true,
          createdAt: DateTime.now(),
        );
      }).toList();
    } catch (e) {
      _errorMessage = ErrorHandler.getFriendlyErrorMessage(e as Exception);
      // Log the actual error for debugging
      ErrorHandler.logError(e, StackTrace.current);
    } finally {
      _isDiscovering = false;
      notifyListeners();
    }
  }

  // Get active printers
  Future<void> getActivePrinters() async {
    _isDiscovering = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _availablePrinters = await _discoveryService.getActivePrinters();
    } catch (e) {
      _errorMessage = ErrorHandler.getFriendlyErrorMessage(e as Exception);
      // Log the actual error for debugging
      ErrorHandler.logError(e, StackTrace.current);
    } finally {
      _isDiscovering = false;
      notifyListeners();
    }
  }

  // Toggle printer selection
  void togglePrinterSelection(PrinterConfig printer) {
    if (_selectedPrinters.any((p) => p.id == printer.id)) {
      _selectedPrinters.removeWhere((p) => p.id == printer.id);
    } else {
      _selectedPrinters.add(printer);
    }
    notifyListeners();
  }

  // Select all printers
  void selectAllPrinters() {
    _selectedPrinters = List.from(_availablePrinters);
    notifyListeners();
  }

  // Clear printer selection
  void clearPrinterSelection() {
    _selectedPrinters.clear();
    notifyListeners();
  }

  // Add manual printer
  Future<void> addManualPrinter(PrinterConfig printer) async {
    try {
      await _discoveryService.addManualPrinter(printer);
      _availablePrinters.add(printer);
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorHandler.getFriendlyErrorMessage(e as Exception);
      // Log the actual error for debugging
      ErrorHandler.logError(e, StackTrace.current);
      notifyListeners();
    }
  }

  // Remove printer
  Future<void> removePrinter(String printerId) async {
    try {
      await _discoveryService.removePrinter(printerId);
      _availablePrinters.removeWhere((p) => p.id == printerId);
      _selectedPrinters.removeWhere((p) => p.id == printerId);
      notifyListeners();
    } catch (e) {
      _errorMessage = ErrorHandler.getFriendlyErrorMessage(e as Exception);
      // Log the actual error for debugging
      ErrorHandler.logError(e, StackTrace.current);
      notifyListeners();
    }
  }

  // Check if printer is selected
  bool isPrinterSelected(PrinterConfig printer) {
    return _selectedPrinters.any((p) => p.id == printer.id);
  }
}