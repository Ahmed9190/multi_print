
class PrintingException implements Exception {
  final String message;

  PrintingException(this.message);

  @override
  String toString() => 'PrintingException: $message';
}

class NoPrintersSelectedException extends PrintingException {
  NoPrintersSelectedException() : super('No printers selected for printing');
}

class PrinterDiscoveryException extends PrintingException {
  PrinterDiscoveryException(String message) : super('Printer discovery failed: $message');
}

class FileShareException extends PrintingException {
  FileShareException(String message) : super('File sharing failed: $message');
}

class HttpServerException extends PrintingException {
  HttpServerException(String message) : super('HTTP server error: $message');
}

class DatabaseException extends PrintingException {
  DatabaseException(String message) : super('Database error: $message');
}

class NetworkPrinterException extends PrintingException {
  NetworkPrinterException(String message) : super('Network printer error: $message');
}

class FileProcessingException extends PrintingException {
  FileProcessingException(String message) : super('File processing error: $message');
}