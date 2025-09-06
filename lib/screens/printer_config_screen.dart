import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_printer/features/printer_management/providers/printer_provider.dart';
import 'package:restaurant_printer/core/models/printer_config.dart';

class PrinterConfigScreen extends StatelessWidget {
  const PrinterConfigScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Printer Configuration'),
      ),
      body: const PrinterConfigContent(),
    );
  }
}

class PrinterConfigContent extends StatelessWidget {
  const PrinterConfigContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<PrinterProvider>(
      builder: (context, printerProvider, child) {
        return Column(
          children: [
            // Discovery controls
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: printerProvider.isDiscovering
                          ? null
                          : () => printerProvider.discoverPrinters(),
                      icon: printerProvider.isDiscovering
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.search),
                      label: Text(
                        printerProvider.isDiscovering
                            ? 'Discovering...'
                            : 'Discover Printers',
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Add manual printer button
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => const AddPrinterDialog(),
                      );
                    },
                  ),
                ],
              ),
            ),
            
            // Error message if any
            if (printerProvider.errorMessage != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Card(
                  color: Colors.red[50],
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      printerProvider.errorMessage!,
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),
                ),
              ),
            
            // Printer list
            Expanded(
              child: printerProvider.availablePrinters.isEmpty
                  ? const Center(
                      child: Text('No printers found. Try discovering printers.'),
                    )
                  : ListView.builder(
                      itemCount: printerProvider.availablePrinters.length,
                      itemBuilder: (context, index) {
                        final printer = printerProvider.availablePrinters[index];
                        final isSelected = printerProvider.isPrinterSelected(printer);
                        
                        return Card(
                          margin: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 4.0,
                          ),
                          child: ListTile(
                            leading: Icon(
                              isSelected ? Icons.print : Icons.print_disabled,
                              color: isSelected ? Colors.green : null,
                            ),
                            title: Text(printer.name),
                            subtitle: Text('${printer.ipAddress}:${printer.port}'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Checkbox(
                                  value: isSelected,
                                  onChanged: (value) {
                                    if (value != null) {
                                      printerProvider.togglePrinterSelection(printer);
                                    }
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete),
                                  onPressed: () {
                                    printerProvider.removePrinter(printer.id);
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
            
            // Selection controls
            if (printerProvider.availablePrinters.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: printerProvider.selectAllPrinters,
                      child: const Text('Select All'),
                    ),
                    ElevatedButton(
                      onPressed: printerProvider.clearPrinterSelection,
                      child: const Text('Clear Selection'),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class AddPrinterDialog extends StatefulWidget {
  const AddPrinterDialog({Key? key}) : super(key: key);

  @override
  State<AddPrinterDialog> createState() => _AddPrinterDialogState();
}

class _AddPrinterDialogState extends State<AddPrinterDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ipController = TextEditingController();
  final _portController = TextEditingController(text: '9100');
  final _modelController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _ipController.dispose();
    _portController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Manual Printer'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Printer Name',
                hintText: 'Kitchen Printer',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a printer name';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _ipController,
              decoration: const InputDecoration(
                labelText: 'IP Address',
                hintText: '192.168.1.100',
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter an IP address';
                }
                // Basic IP validation
                final ipRegExp = RegExp(
                  r'^(\d{1,3})\.(\d{1,3})\.(\d{1,3})\.(\d{1,3})$',
                );
                if (!ipRegExp.hasMatch(value)) {
                  return 'Please enter a valid IP address';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _portController,
              decoration: const InputDecoration(
                labelText: 'Port',
                hintText: '9100',
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter a port';
                }
                final port = int.tryParse(value);
                if (port == null || port < 1 || port > 65535) {
                  return 'Please enter a valid port (1-65535)';
                }
                return null;
              },
            ),
            TextFormField(
              controller: _modelController,
              decoration: const InputDecoration(
                labelText: 'Model (Optional)',
                hintText: 'EPSON TM-T88V',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              // Create printer config
              final printer = PrinterConfig(
                id: 'manual_${DateTime.now().millisecondsSinceEpoch}',
                name: _nameController.text,
                ipAddress: _ipController.text,
                port: int.parse(_portController.text),
                model: _modelController.text.isEmpty
                    ? 'Unknown Model'
                    : _modelController.text,
                isEnabled: true,
                createdAt: DateTime.now(),
              );
              
              // Add to provider
              Provider.of<PrinterProvider>(context, listen: false)
                  .addManualPrinter(printer);
              
              Navigator.pop(context);
            }
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}