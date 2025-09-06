# Native Implementation Requirements

## Windows HTTP Server Implementation

### Requirements
1. Start an HTTP server on port 8080 when the application launches
2. Accept file uploads via POST requests to `/upload`
3. Save received files to a temporary directory
4. Notify the Flutter application when a file is received
5. Support CORS for local network access

### Method Channel Interface
The Flutter application expects the following method channel implementation:

```kotlin
// Method Channel Name: restaurant_printer/platform
MethodChannel("restaurant_printer/platform")

// Methods:
- startHttpServer(Map<String, Object> arguments)
  Arguments:
    - port: int (default: 8080)
    - allowedOrigins: List<String> (default: ["*"])
  
- stopHttpServer()
  
- isHttpServerRunning(): boolean
```

### File Notification
When a file is received via HTTP, the native code should invoke the following method on the Flutter side:

```kotlin
// Notify Flutter that a file was received
methodChannel.invokeMethod("httpFileReceived", Map<String, Object> fileData)
  
File Data Structure:
- fileName: String (original file name)
- filePath: String (full path to saved file)
- fileSize: int (size in bytes)
- mimeType: String (detected MIME type)
- receivedAt: String (ISO timestamp)
```

### HTTP Server Implementation (C++/Win32)
The HTTP server should be implemented using Windows HTTP Server API (HTTP.sys) for optimal performance.

## Android Share Intent Handler

### Requirements
1. Handle `android.intent.action.SEND` intents for PDF and image files
2. Extract file data from the intent
3. Save files to internal storage
4. Notify the Flutter application when a file is shared
5. Return appropriate result codes to the calling app

### Intent Filters
The AndroidManifest.xml should include the following intent filters:

```xml
<!-- File sharing intents for automatic printing -->
<intent-filter>
    <action android:name="android.intent.action.SEND" />
    <category android:name="android.intent.category.DEFAULT" />
    <data android:mimeType="application/pdf" />
</intent-filter>
<intent-filter>
    <action android:name="android.intent.action.SEND" />
    <category android:name="android.intent.category.DEFAULT" />
    <data android:mimeType="image/*" />
</intent-filter>
```

### Method Channel Interface
The Flutter application expects the following method channel implementation:

```kotlin
// Method Channel Name: restaurant_printer/platform
MethodChannel("restaurant_printer/platform")

// Methods:
- getSharedFile(): Map<String, Object>
  Returns file information or null if no file was shared
  
  File Information Structure:
  - fileName: String (original file name)
  - filePath: String (full path to saved file)
  - fileSize: int (size in bytes)
  - mimeType: String (detected MIME type)
  - sharedAt: String (ISO timestamp)
```

## Windows Printing Implementation

### Requirements
1. Send raw data to network printers via TCP/IP
2. Support ESC/POS and PCL printer languages
3. Handle printer communication errors gracefully
4. Support both USB and network printers
5. Implement printer status checking

### Method Channel Interface
The Flutter application expects the following method channel implementation:

```kotlin
// Method Channel Name: restaurant_printer/printing
MethodChannel("restaurant_printer/printing")

// Methods:
- printToNetworkPrinter(Map<String, Object> arguments)
  Arguments:
    - printerIP: String (IP address of the printer)
    - port: int (default: 9100)
    - fileData: byte[] (raw file data to print)
    - fileType: String ("pdf", "image")
    - fileName: String (original file name)
  Returns: boolean (success/failure)

- isPrinterReachable(Map<String, Object> arguments)
  Arguments:
    - printerIP: String (IP address of the printer)
    - port: int (default: 9100)
    - timeout: int (seconds, default: 5)
  Returns: boolean (reachable/unreachable)
```

## Android Printing Implementation

### Requirements
1. Use Android Print Manager framework
2. Support PDF and image printing
3. Handle printer discovery and selection
4. Implement print job status tracking
5. Support print job cancellation

### Method Channel Interface
The Flutter application expects the following method channel implementation:

```kotlin
// Method Channel Name: restaurant_printer/printing
MethodChannel("restaurant_printer/printing")

// Methods:
- printToNetworkPrinter(Map<String, Object> arguments)
  Arguments:
    - printerIP: String (IP address of the printer)
    - port: int (default: 9100)
    - fileData: byte[] (raw file data to print)
    - fileType: String ("pdf", "image")
    - fileName: String (original file name)
  Returns: boolean (success/failure)

- discoverPrinters(Map<String, Object> arguments)
  Arguments:
    - networkSegment: String (e.g., "192.168.1")
    - timeout: int (seconds, default: 30)
    - protocols: List<String> (["IPP", "Raw"])
  Returns: List<Map<String, Object>> (printer information)
  
  Printer Information Structure:
  - id: String (unique printer identifier)
  - name: String (printer name)
  - ipAddress: String (IP address)
  - port: int (port number)
  - model: String (printer model)
  - protocol: String (communication protocol)
  - isReachable: boolean (connectivity status)

- isPrinterReachable(Map<String, Object> arguments)
  Arguments:
    - printerIP: String (IP address of the printer)
    - port: int (default: 9100)
    - timeout: int (seconds, default: 5)
  Returns: boolean (reachable/unreachable)
```

## Error Handling

### Common Error Types
1. **Network Errors**: Connection timeouts, unreachable hosts
2. **File Errors**: Invalid file formats, insufficient permissions
3. **Printer Errors**: Out of paper, offline, communication failures
4. **System Errors**: Insufficient memory, disk space issues

### Error Reporting
Native implementations should report errors to Flutter using standard exception handling:

```kotlin
try {
    // Native operation
} catch (e: Exception) {
    // Convert to appropriate Flutter exception
    result.error("ERROR_CODE", "Error message", null);
}
```

## Performance Considerations

1. **Threading**: Use background threads for I/O operations to avoid blocking the UI
2. **Memory Management**: Efficiently manage file buffers and avoid memory leaks
3. **Connection Pooling**: Reuse network connections where appropriate
4. **Caching**: Cache printer discovery results to reduce network traffic
5. **Resource Cleanup**: Properly dispose of resources when no longer needed

## Security Considerations

1. **File Validation**: Validate all received files before processing
2. **Network Security**: Use secure connections where possible
3. **Permissions**: Request only necessary Android permissions
4. **Data Encryption**: Encrypt sensitive configuration data
5. **Input Sanitization**: Sanitize all input data to prevent injection attacks