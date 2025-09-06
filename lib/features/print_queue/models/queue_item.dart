import 'package:restaurant_printer/core/models/print_job.dart';

class QueueItem {
  final PrintJob printJob;
  final DateTime addedAt;
  final int priority;

  QueueItem({
    required this.printJob,
    required this.addedAt,
    this.priority = 0, // Higher number means higher priority
  });

  QueueItem copyWith({PrintJob? printJob, DateTime? addedAt, int? priority}) {
    return QueueItem(
      printJob: printJob ?? this.printJob,
      addedAt: addedAt ?? this.addedAt,
      priority: priority ?? this.priority,
    );
  }
}
