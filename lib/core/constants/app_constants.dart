
class AppConstants {
  // Network settings
  static const int httpServerPort = 8080;
  static const int printerPort = 9100;
  static const int discoveryTimeoutSeconds = 30;
  static const int networkTimeoutSeconds = 10;
  
  // Retry settings
  static const int maxRetryAttempts = 5;
  static const int retryBackoffBaseSeconds = 2;
  static const int maxRetryDelaySeconds = 300; // 5 minutes
  
  // Database settings
  static const String databaseName = 'restaurant_printer.db';
  static const int databaseVersion = 1;
  
  // File processing
  static const List<String> supportedFileExtensions = ['.pdf', '.jpg', '.jpeg', '.png'];
  
  // Platform channels
  static const String platformChannel = 'restaurant_printer/platform';
  static const String printingChannel = 'restaurant_printer/printing';
  
  // Work manager
  static const String backgroundRetryTask = 'restaurant_printer_retry_task';
}