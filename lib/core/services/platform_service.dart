import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:network_info_plus/network_info_plus.dart';
import 'package:restaurant_printer/core/constants/app_constants.dart';
import 'package:restaurant_printer/core/exceptions/printing_exceptions.dart';
import 'package:restaurant_printer/features/printer_management/models/network_printer.dart';

class PlatformService {
  static const _platform = MethodChannel(AppConstants.platformChannel);
  static const _printingChannel = MethodChannel(AppConstants.printingChannel);

  // Windows HTTP server for file receiving with callback
  Future<void> startWindowsHttpServerWithCallback(
    Function(Map<String, dynamic>) onFileReceived,
  ) async {
    try {
      // Register the callback for file notifications
      _platform.setMethodCallHandler((call) async {
        if (call.method == 'httpFileReceived') {
          final fileData = call.arguments as Map<dynamic, dynamic>;
          // Convert dynamic keys to String keys
          final stringKeyData = Map<String, dynamic>.from(
            fileData.map((key, value) => MapEntry(key.toString(), value)),
          );
          onFileReceived(stringKeyData);
        }
      });

      // Start the HTTP server
      await _platform.invokeMethod('startHttpServer', {
        'port': AppConstants.httpServerPort,
        'allowedOrigins': ['*'], // Local network only
      });
    } catch (e) {
      throw HttpServerException(
        'Failed to start HTTP server with callback: $e',
      );
    }
  }

  // Android file sharing intent handler
  Future<File?> handleAndroidFileShare() async {
    try {
      final result = await _platform.invokeMethod('getSharedFile');
      if (result != null) {
        return File(result['filePath']);
      }
      return null;
    } catch (e) {
      throw FileShareException('Failed to handle shared file: $e');
    }
  }

  // Network printer discovery
  Future<List<NetworkPrinter>> discoverNetworkPrinters() async {
    try {
      // First get local IP to determine network range
      final networkInfo = NetworkInfo();
      final wifiIP = await networkInfo.getWifiIP();

      if (wifiIP == null) {
        throw PrinterDiscoveryException('Unable to determine local IP address');
      }

      // Extract network segment (e.g., 192.168.1.x -> 192.168.1)
      final ipParts = wifiIP.split('.');
      if (ipParts.length != 4) {
        throw PrinterDiscoveryException('Invalid IP address format: $wifiIP');
      }

      final networkSegment = '${ipParts[0]}.${ipParts[1]}.${ipParts[2]}';

      final result = await _platform.invokeMethod('discoverPrinters', {
        'networkSegment': networkSegment,
        'timeout': AppConstants.discoveryTimeoutSeconds,
        'protocols': ['IPP', 'Raw'], // Supported protocols
      });

      if (result is List) {
        return result
            .map((data) => NetworkPrinter.fromPlatformData(data))
            .toList();
      }

      return [];
    } catch (e) {
      if (e is PrinterDiscoveryException) {
        rethrow;
      }
      throw PrinterDiscoveryException('Printer discovery failed: $e');
    }
  }

  // Get device network information
  Future<String?> getLocalIPAddress() async {
    try {
      final networkInfo = NetworkInfo();
      return await networkInfo.getWifiIP();
    } catch (e) {
      throw PrinterDiscoveryException('Failed to get local IP address: $e');
    }
  }

  // Platform-specific printing implementation
  Future<bool> printToNetworkPrinter(
    String printerIP,
    String filePath,
    String fileType,
    String fileName,
  ) async {
    try {
      final result = await _printingChannel
          .invokeMethod('printToNetworkPrinter', {
            'printerIP': printerIP,
            'port': AppConstants.printerPort,
            'fileData': File(filePath).readAsBytesSync(),
            'fileType': fileType,
            'fileName': fileName,
          });

      return result == true;
    } catch (e) {
      throw NetworkPrinterException('Print failed for $printerIP: $e');
    }
  }

  // Check if printer is reachable
  Future<bool> isPrinterReachable(String printerIP) async {
    try {
      final result = await _platform.invokeMethod('isPrinterReachable', {
        'printerIP': printerIP,
        'port': AppConstants.printerPort,
        'timeout': AppConstants.networkTimeoutSeconds,
      });

      return result == true;
    } catch (e) {
      return false;
    }
  }
}
