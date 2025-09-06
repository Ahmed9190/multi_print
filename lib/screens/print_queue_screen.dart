import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_printer/features/print_queue/providers/queue_provider.dart';
import 'package:restaurant_printer/core/models/print_job.dart';

class PrintQueueScreen extends StatelessWidget {
  const PrintQueueScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Print Queue'),
      ),
      body: const PrintQueueContent(),
    );
  }
}

class PrintQueueContent extends StatelessWidget {
  const PrintQueueContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<QueueProvider>(
      builder: (context, queueProvider, child) {
        return Column(
          children: [
            // Queue status
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Column(
                        children: [
                          const Text(
                            'Active',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('${queueProvider.queueSize}'),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            'Completed',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text('${queueProvider.completedJobs.length}'),
                        ],
                      ),
                      Column(
                        children: [
                          const Text(
                            'Status',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(
                            queueProvider.isProcessing ? 'Processing' : 'Idle',
                            style: TextStyle(
                              color: queueProvider.isProcessing
                                  ? Colors.green
                                  : Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            
            // Tabs for active and completed jobs
            Expanded(
              child: DefaultTabController(
                length: 2,
                child: Column(
                  children: [
                    const TabBar(
                      tabs: [
                        Tab(text: 'Active'),
                        Tab(text: 'Completed'),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          // Active jobs tab
                          queueProvider.activeJobs.isEmpty
                              ? const Center(
                                  child: Text('No active print jobs'),
                                )
                              : ListView.builder(
                                  itemCount: queueProvider.activeJobs.length,
                                  itemBuilder: (context, index) {
                                    final job = queueProvider.activeJobs[index];
                                    return JobListItem(
                                      job: job,
                                      isCompleted: false,
                                    );
                                  },
                                ),
                          // Completed jobs tab
                          queueProvider.completedJobs.isEmpty
                              ? const Center(
                                  child: Text('No completed print jobs'),
                                )
                              : ListView.builder(
                                  itemCount: queueProvider.completedJobs.length,
                                  itemBuilder: (context, index) {
                                    final job = queueProvider.completedJobs[index];
                                    return JobListItem(
                                      job: job,
                                      isCompleted: true,
                                    );
                                  },
                                ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class JobListItem extends StatelessWidget {
  final PrintJob job;
  final bool isCompleted;

  const JobListItem({
    Key? key,
    required this.job,
    required this.isCompleted,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: 16.0,
        vertical: 4.0,
      ),
      child: ExpansionTile(
        leading: Icon(
          _getJobStatusIcon(job),
          color: _getJobStatusColor(job),
        ),
        title: Text(job.fileName),
        subtitle: Text(
          '${job.targetPrinterIPs.length} printers',
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('File: ${job.fileName}'),
                Text('Type: ${job.fileType.name}'),
                Text('Created: ${job.createdAt}'),
                if (job.lastAttempt != null)
                  Text('Last attempt: ${job.lastAttempt}'),
                if (job.retryCount > 0)
                  Text('Retries: ${job.retryCount}'),
                if (job.errorMessage != null)
                  Text(
                    'Error: ${job.errorMessage}',
                    style: const TextStyle(color: Colors.red),
                  ),
                const SizedBox(height: 8),
                const Text(
                  'Printer Status:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                ...job.printerStatuses.entries.map(
                  (entry) => Row(
                    children: [
                      Icon(
                        _getStatusIcon(entry.value),
                        size: 16,
                        color: _getStatusColor(entry.value),
                      ),
                      const SizedBox(width: 8),
                      Text('${entry.key}: ${entry.value.name}'),
                    ],
                  ),
                ),
                if (!isCompleted && !job.isCompleted)
                  Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Row(
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            // Cancel job
                            Provider.of<QueueProvider>(context, listen: false)
                                .cancelJob(job.id);
                          },
                          child: const Text('Cancel'),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getJobStatusIcon(PrintJob job) {
    if (job.isCompleted) {
      return job.allPrintersSuccessful ? Icons.check_circle : Icons.error;
    } else if (job.hasFailures) {
      return Icons.warning;
    } else {
      return Icons.print;
    }
  }

  Color _getJobStatusColor(PrintJob job) {
    if (job.isCompleted) {
      return job.allPrintersSuccessful ? Colors.green : Colors.red;
    } else if (job.hasFailures) {
      return Colors.orange;
    } else {
      return Colors.blue;
    }
  }

  IconData _getStatusIcon(PrintStatus status) {
    switch (status) {
      case PrintStatus.success:
        return Icons.check_circle;
      case PrintStatus.failed:
        return Icons.error;
      case PrintStatus.printing:
        return Icons.print;
      case PrintStatus.pending:
        return Icons.hourglass_empty;
    }
  }

  Color _getStatusColor(PrintStatus status) {
    switch (status) {
      case PrintStatus.success:
        return Colors.green;
      case PrintStatus.failed:
        return Colors.red;
      case PrintStatus.printing:
        return Colors.blue;
      case PrintStatus.pending:
        return Colors.grey;
    }
  }
}