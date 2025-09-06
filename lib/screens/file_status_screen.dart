import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_printer/features/file_processing/providers/file_provider.dart';

class FileStatusScreen extends StatelessWidget {
  const FileStatusScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('File Status'),
      ),
      body: const FileStatusContent(),
    );
  }
}

class FileStatusContent extends StatelessWidget {
  const FileStatusContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<FileProvider>(
      builder: (context, fileProvider, child) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // File information card
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current File',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (fileProvider.currentFile != null) ...[
                        Text('Name: ${fileProvider.currentFile!.path.split('/').last}'),
                        Text('Path: ${fileProvider.currentFile!.path}'),
                        FutureBuilder(
                          future: fileProvider.currentFile!.length(),
                          builder: (context, snapshot) {
                            if (snapshot.hasData) {
                              return Text('Size: ${_formatBytes(snapshot.data!)}');
                            } else {
                              return const Text('Size: Calculating...');
                            }
                          },
                        ),
                      ] else ...[
                        const Text('No file selected'),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton.icon(
                            onPressed: fileProvider.isProcessing
                                ? null
                                : () async {
                                    // Actually open a file picker
                                    await fileProvider.receiveFile();
                                  },
                            icon: const Icon(Icons.upload_file),
                            label: const Text('Select File'),
                          ),
                          ElevatedButton.icon(
                            onPressed: fileProvider.currentFile == null || fileProvider.isProcessing
                                ? null
                                : () => fileProvider.processFile(),
                            icon: const Icon(Icons.transform),
                            label: const Text('Process File'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Processing status
              if (fileProvider.isProcessing) ...[
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Text(
                          'Processing File',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 8),
                        LinearProgressIndicator(),
                        SizedBox(height: 8),
                        Text('Please wait...'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              // Error message
              if (fileProvider.errorMessage != null) ...[
                Card(
                  color: Colors.red[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      fileProvider.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              
              // Processed file information
              if (fileProvider.processedFile != null) ...[
                const Text(
                  'Processed File',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Type: ${fileProvider.processedFile!.fileType.name}'),
                        Text('Pages: ${fileProvider.processedFile!.pages}'),
                        const SizedBox(height: 8),
                        const Text('Ready for printing'),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}