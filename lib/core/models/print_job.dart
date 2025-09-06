
class PrintJob {
  final String id;
  final String fileName;
  final String filePath;
  final FileType fileType;
  final List<String> targetPrinterIPs;
  final DateTime createdAt;
  final Map<String, PrintStatus> printerStatuses;
  final int retryCount;
  final DateTime? lastAttempt;
  final bool isCompleted;
  final String? errorMessage;

  PrintJob({
    required this.id,
    required this.fileName,
    required this.filePath,
    required this.fileType,
    required this.targetPrinterIPs,
    required this.createdAt,
    required this.printerStatuses,
    this.retryCount = 0,
    this.lastAttempt,
    this.isCompleted = false,
    this.errorMessage,
  });

  // Business logic - Restaurant operations
  bool get allPrintersSuccessful => 
      targetPrinterIPs.every((ip) => 
          printerStatuses[ip] == PrintStatus.success);

  bool get hasFailures => 
      printerStatuses.values.contains(PrintStatus.failed);

  bool get needsRetry => 
      !isCompleted && hasFailures && retryCount < 5;

  List<String> get failedPrinters => 
      targetPrinterIPs.where((ip) => 
          printerStatuses[ip] == PrintStatus.failed).toList();

  // Create retry job with exponential backoff
  PrintJob createRetryJob() {
    return PrintJob(
      id: id,
      fileName: fileName,
      filePath: filePath,
      fileType: fileType,
      targetPrinterIPs: failedPrinters,
      createdAt: createdAt,
      printerStatuses: Map.fromEntries(
        failedPrinters.map((ip) => MapEntry(ip, PrintStatus.pending))
      ),
      retryCount: retryCount + 1,
      lastAttempt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'fileName': fileName,
    'filePath': filePath,
    'fileType': fileType.name,
    'targetPrinterIPs': targetPrinterIPs,
    'createdAt': createdAt.toIso8601String(),
    'printerStatuses': printerStatuses.map((k, v) => MapEntry(k, v.name)),
    'retryCount': retryCount,
    'lastAttempt': lastAttempt?.toIso8601String(),
    'isCompleted': isCompleted,
    'errorMessage': errorMessage,
  };

  factory PrintJob.fromJson(Map<String, dynamic> json) => PrintJob(
    id: json['id'],
    fileName: json['fileName'],
    filePath: json['filePath'],
    fileType: FileType.values.byName(json['fileType']),
    targetPrinterIPs: List<String>.from(json['targetPrinterIPs']),
    createdAt: DateTime.parse(json['createdAt']),
    printerStatuses: Map<String, PrintStatus>.fromEntries(
      (json['printerStatuses'] as Map).entries.map((e) =>
          MapEntry(e.key, PrintStatus.values.byName(e.value)))
    ),
    retryCount: json['retryCount'] ?? 0,
    lastAttempt: json['lastAttempt'] != null 
        ? DateTime.parse(json['lastAttempt']) 
        : null,
    isCompleted: json['isCompleted'] ?? false,
    errorMessage: json['errorMessage'],
  );
}

enum FileType { pdf, image }
enum PrintStatus { pending, printing, success, failed }