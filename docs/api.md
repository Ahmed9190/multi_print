# API Documentation

## Overview

The Restaurant Multi-Printer Utility provides several APIs for integration with other systems and for platform-specific functionality.

## Platform Channels

### Windows HTTP Server API

The Windows version includes an HTTP server for receiving files to print.

#### Endpoint
```
POST http://[device-ip]:8080/upload
```

#### Request
- **Method**: POST
- **Content-Type**: multipart/form-data
- **Parameters**:
  - file: The file to be printed
  - printers: (Optional) Comma-separated list of printer IP addresses

#### Response
- **Success**: 200 OK with JSON response
- **Error**: Appropriate HTTP error code with JSON error message

#### Example Request
```bash
curl -F "file=@invoice.pdf" http://192.168.1.100:8080/upload
```

#### Example Response
```json
{
  "status": "success",
  "jobId": "job_1234567890_123",
  "message": "Print job queued successfully",
  "printers": [
    "192.168.1.101",
    "192.168.1.102"
  ]
}
```

### Android Intent API

The Android version can receive files through the system share intent.

#### Intent Filter
```xml
<intent-filter>
  <action android:name="android.intent.action.SEND" />
  <category android:name="android.intent.category.DEFAULT" />
  <data android:mimeType="application/pdf" />
  <data android:mimeType="image/*" />
</intent-filter>
```

#### Usage
Any application can share PDF or image files to this application using the standard Android share functionality.

## Native Platform APIs

### Windows Printing API

The Windows version uses native Windows printing APIs for optimal performance.

#### Method Channel
```
restaurant_printer/printing
```

#### Methods

##### printToNetworkPrinter
Sends a file to a network printer.

**Parameters**:
- printerIP (String): IP address of the printer
- port (int): Port number (default 9100)
- fileData (Uint8List): Binary data of the file to print
- fileType (String): Type of file ("pdf", "image")
- fileName (String): Original file name

**Returns**: Boolean indicating success or failure

##### isPrinterReachable
Checks if a printer is reachable on the network.

**Parameters**:
- printerIP (String): IP address of the printer
- port (int): Port number (default 9100)
- timeout (int): Timeout in seconds

**Returns**: Boolean indicating if the printer is reachable

##### startHttpServer
Starts the HTTP server for file receiving.

**Parameters**:
- port (int): Port number for the server
- allowedOrigins (List<String>): List of allowed origins

**Returns**: Boolean indicating success or failure

##### discoverPrinters
Discovers network printers.

**Parameters**:
- networkSegment (String): Network segment to scan (e.g., "192.168.1")
- timeout (int): Timeout in seconds
- protocols (List<String>): Supported protocols ("IPP", "Raw")

**Returns**: List of discovered printers with details

### Android Printing API

The Android version uses the Android Print Manager framework.

#### Method Channel
```
restaurant_printer/printing
```

#### Methods

##### printToNetworkPrinter
Sends a file to a network printer.

**Parameters**:
- printerIP (String): IP address of the printer
- port (int): Port number (default 9100)
- fileData (Uint8List): Binary data of the file to print
- fileType (String): Type of file ("pdf", "image")
- fileName (String): Original file name

**Returns**: Boolean indicating success or failure

##### isPrinterReachable
Checks if a printer is reachable on the network.

**Parameters**:
- printerIP (String): IP address of the printer
- port (int): Port number (default 9100)
- timeout (int): Timeout in seconds

**Returns**: Boolean indicating if the printer is reachable

##### getSharedFile
Retrieves a file shared through the Android share intent.

**Parameters**: None

**Returns**: Map with filePath and metadata

##### discoverPrinters
Discovers network printers.

**Parameters**:
- networkSegment (String): Network segment to scan (e.g., "192.168.1")
- timeout (int): Timeout in seconds
- protocols (List<String>): Supported protocols ("IPP", "Raw")

**Returns**: List of discovered printers with details

## Database API

The application uses SQLite for data persistence.

### Print Jobs Table

#### Schema
```sql
CREATE TABLE print_jobs (
  id TEXT PRIMARY KEY,
  fileName TEXT NOT NULL,
  filePath TEXT NOT NULL,
  fileType TEXT NOT NULL,
  targetPrinterIPs TEXT NOT NULL,
  createdAt TEXT NOT NULL,
  printerStatuses TEXT NOT NULL,
  retryCount INTEGER DEFAULT 0,
  lastAttempt TEXT,
  isCompleted INTEGER DEFAULT 0,
  errorMessage TEXT
);
```

#### Fields
- **id**: Unique identifier for the print job
- **fileName**: Original file name
- **filePath**: Path to the file on the device
- **fileType**: Type of file ("pdf", "image")
- **targetPrinterIPs**: JSON array of printer IP addresses
- **createdAt**: Timestamp when the job was created
- **printerStatuses**: JSON object mapping printer IPs to statuses
- **retryCount**: Number of retry attempts
- **lastAttempt**: Timestamp of the last print attempt
- **isCompleted**: Boolean indicating if the job is completed
- **errorMessage**: Error message if the job failed

### Printers Table

#### Schema
```sql
CREATE TABLE printers (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  ipAddress TEXT NOT NULL,
  port INTEGER NOT NULL,
  model TEXT NOT NULL,
  isEnabled INTEGER NOT NULL,
  createdAt TEXT NOT NULL,
  lastUsed TEXT
);
```

#### Fields
- **id**: Unique identifier for the printer
- **name**: User-friendly name for the printer
- **ipAddress**: IP address of the printer
- **port**: Port number for the printer
- **model**: Printer model
- **isEnabled**: Boolean indicating if the printer is enabled
- **createdAt**: Timestamp when the printer was added
- **lastUsed**: Timestamp when the printer was last used

## Service APIs

### Print Queue Service

#### Methods

##### submitPrintJob
Submits a new print job to the queue.

**Parameters**:
- file (File): The file to print
- printerIPs (List<String>): List of printer IP addresses

**Returns**: Future<void>

##### cancelJob
Cancels a pending print job.

**Parameters**:
- jobId (String): ID of the job to cancel

**Returns**: Future<void>

### Printer Discovery Service

#### Methods

##### discoverNetworkPrinters
Discovers network printers.

**Parameters**: None

**Returns**: Future<List<NetworkPrinter>>

##### getActivePrinters
Gets all active (enabled and reachable) printers.

**Parameters**: None

**Returns**: Future<List<PrinterConfig>>

##### addManualPrinter
Adds a printer manually.

**Parameters**:
- printer (PrinterConfig): Printer configuration

**Returns**: Future<void>

##### removePrinter
Removes a printer.

**Parameters**:
- printerId (String): ID of the printer to remove

**Returns**: Future<void>

### File Processing Service

#### Methods

##### processFile
Processes a file for printing.

**Parameters**:
- file (File): The file to process

**Returns**: Future<ProcessedFile>

##### validateFile
Validates a file before processing.

**Parameters**:
- file (File): The file to validate

**Returns**: Future<bool>

## Data Models

### PrintJob

#### Properties
- id (String): Unique identifier
- fileName (String): Original file name
- filePath (String): Path to the file
- fileType (FileType): Type of file
- targetPrinterIPs (List<String>): List of printer IP addresses
- createdAt (DateTime): Creation timestamp
- printerStatuses (Map<String, PrintStatus>): Status for each printer
- retryCount (int): Number of retries
- lastAttempt (DateTime?): Last attempt timestamp
- isCompleted (bool): Completion status
- errorMessage (String?): Error message

#### Computed Properties
- allPrintersSuccessful (bool): True if all printers succeeded
- hasFailures (bool): True if any printer failed
- needsRetry (bool): True if the job needs to be retried
- failedPrinters (List<String>): List of failed printer IPs

#### Methods
- createRetryJob(): Creates a new job for retrying failed printers
- toJson(): Converts to JSON map
- static fromJson(): Creates from JSON map

### PrinterConfig

#### Properties
- id (String): Unique identifier
- name (String): Printer name
- ipAddress (String): IP address
- port (int): Port number
- model (String): Printer model
- isEnabled (bool): Enabled status
- createdAt (DateTime): Creation timestamp
- lastUsed (DateTime?): Last used timestamp

#### Methods
- copyWith(): Creates a copy with modified properties
- toJson(): Converts to JSON map
- static fromJson(): Creates from JSON map

### ProcessedFile

#### Properties
- originalFile (File): Original file
- processedBytes (Uint8List): Processed file data
- fileType (FileType): Type of processed file
- pages (int): Number of pages

## Enums

### FileType
- pdf
- image

### PrintStatus
- pending
- printing
- success
- failed

## Error Types

### PrintingException
Base exception class for all printing-related errors.

### Specific Exception Types
- NoPrintersSelectedException
- PrinterDiscoveryException
- FileShareException
- HttpServerException
- DatabaseException
- NetworkPrinterException
- FileProcessingException

## Constants

### AppConstants
- databaseName: Name of the SQLite database
- databaseVersion: Database schema version
- httpServerPort: Default HTTP server port
- printerPort: Default printer port
- discoveryTimeoutSeconds: Timeout for printer discovery
- networkTimeoutSeconds: Timeout for network operations
- maxRetryAttempts: Maximum number of retry attempts
- retryBackoffBaseSeconds: Base seconds for retry backoff
- maxRetryDelaySeconds: Maximum delay between retries
- platformChannel: Method channel name for platform integration
- printingChannel: Method channel name for printing operations
- backgroundRetryTask: Identifier for background retry task