
enum JobStatus {
  pending,
  inProgress,
  completed,
  failed,
  cancelled,
}

class JobStatusUpdate {
  final String jobId;
  final String printerId;
  final JobStatus status;
  final DateTime timestamp;
  final String? errorMessage;

  JobStatusUpdate({
    required this.jobId,
    required this.printerId,
    required this.status,
    required this.timestamp,
    this.errorMessage,
  });

  Map<String, dynamic> toJson() => {
        'jobId': jobId,
        'printerId': printerId,
        'status': status.name,
        'timestamp': timestamp.toIso8601String(),
        'errorMessage': errorMessage,
      };

  factory JobStatusUpdate.fromJson(Map<String, dynamic> json) =>
      JobStatusUpdate(
        jobId: json['jobId'],
        printerId: json['printerId'],
        status: JobStatus.values.byName(json['status']),
        timestamp: DateTime.parse(json['timestamp']),
        errorMessage: json['errorMessage'],
      );
}