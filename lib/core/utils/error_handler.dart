import 'package:flutter/material.dart';
import 'package:restaurant_printer/core/exceptions/printing_exceptions.dart';

class ErrorHandler {
  /// Shows a snackbar with the error message
  static void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 5),
      ),
    );
  }

  /// Shows a dialog with the error message
  static void showErrorDialog(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  /// Maps exception types to user-friendly messages
  static String getFriendlyErrorMessage(Exception e) {
    if (e is NoPrintersSelectedException) {
      return 'Please select at least one printer before printing.';
    } else if (e is PrinterDiscoveryException) {
      return 'Failed to discover printers on the network. Please check your network connection and try again.';
    } else if (e is FileShareException) {
      return 'Failed to receive the file. Please try again.';
    } else if (e is HttpServerException) {
      return 'Failed to start the HTTP server. Please check if the port is available and try again.';
    } else if (e is DatabaseException) {
      return 'A database error occurred. Please restart the application.';
    } else if (e is NetworkPrinterException) {
      return 'Failed to communicate with the printer. Please check the printer connection and try again.';
    } else if (e is FileProcessingException) {
      return 'Failed to process the file. Please check the file format and try again.';
    } else {
      // Generic error message for unknown exceptions
      return 'An unexpected error occurred. Please try again.';
    }
  }

  /// Logs the error for debugging purposes
  static void logError(Exception e, StackTrace stackTrace) {
    // In a real application, you would send this to a logging service
    debugPrint('Error: ${e.toString()}');
    debugPrint('Stack trace: ${stackTrace.toString()}');
  }
}