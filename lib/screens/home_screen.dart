import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_printer/features/file_processing/providers/file_provider.dart';
import 'package:restaurant_printer/features/print_queue/providers/queue_provider.dart';
import 'package:restaurant_printer/features/printer_management/providers/printer_provider.dart';
import 'package:restaurant_printer/screens/print_queue_screen.dart';
import 'package:restaurant_printer/screens/printer_config_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Printer'),
      ),
      body: const HomeScreenContent(),
    );
  }
}

class HomeScreenContent extends StatelessWidget {
  const HomeScreenContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer3<PrinterProvider, QueueProvider, FileProvider>(
      builder: (context, printerProvider, queueProvider, fileProvider, child) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // File status card
              Card(
                child: ListTile(
                  leading: const Icon(Icons.file_present),
                  title: const Text('Current File'),
                  subtitle: Text(
                    fileProvider.currentFile?.path.split('/').last ??
                        'No file selected',
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.upload_file),
                    onPressed: () async {
                      // Open file picker to select a file
                      await fileProvider.receiveFile();
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Printer status card
              Card(
                child: ListTile(
                  leading: const Icon(Icons.print),
                  title: const Text('Selected Printers'),
                  subtitle: Text(
                    '${printerProvider.selectedPrintersCount} printers selected',
                  ),
                  trailing: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrinterConfigScreen(),
                        ),
                      );
                    },
                    child: const Text('Configure'),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Queue status card
              Card(
                child: ListTile(
                  leading: const Icon(Icons.playlist_play),
                  title: const Text('Print Queue'),
                  subtitle: Text('${queueProvider.queueSize} jobs in queue'),
                  trailing: IconButton(
                    icon: const Icon(Icons.list),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PrintQueueScreen(),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Quick actions
              const Text(
                'Quick Actions',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: printerProvider.selectedPrinters.isEmpty
                          ? null
                          : () {
                              // Show printer status
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                      '${printerProvider.selectedPrintersCount} printers ready for automatic printing'),
                                ),
                              );
                            },
                      icon: const Icon(Icons.info),
                      label: const Text('Printer Status'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
