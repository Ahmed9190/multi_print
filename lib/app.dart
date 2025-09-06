import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:restaurant_printer/core/services/database_service.dart';
import 'package:restaurant_printer/core/services/platform_service.dart';
import 'package:restaurant_printer/core/services/background_service.dart';
import 'package:restaurant_printer/features/print_queue/services/print_queue_service.dart';
import 'package:restaurant_printer/features/printer_management/services/printer_discovery_service.dart';
import 'package:restaurant_printer/features/file_processing/services/file_receiver_service.dart';
import 'package:restaurant_printer/features/file_processing/services/file_processor_service.dart';
import 'package:restaurant_printer/features/file_processing/services/automatic_file_handler.dart';
import 'package:restaurant_printer/features/file_processing/providers/file_provider.dart';
import 'package:restaurant_printer/features/printer_management/providers/printer_provider.dart';
import 'package:restaurant_printer/features/print_queue/providers/queue_provider.dart';
import 'package:restaurant_printer/screens/home_screen.dart';

class RestaurantPrinterApp extends StatefulWidget {
  final DatabaseService databaseService;
  final PlatformService platformService;
  final BackgroundService backgroundService;
  final PrintQueueService printQueueService;

  const RestaurantPrinterApp({
    super.key,
    required this.databaseService,
    required this.platformService,
    required this.backgroundService,
    required this.printQueueService,
  });

  @override
  State<RestaurantPrinterApp> createState() => _RestaurantPrinterAppState();
}

class _RestaurantPrinterAppState extends State<RestaurantPrinterApp> {
  late AutomaticFileHandler _automaticFileHandler;

  @override
  void initState() {
    super.initState();
    
    // Initialize automatic file handler after the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAutomaticFileHandler();
    });
  }

  void _initializeAutomaticFileHandler() {
    final printerProvider = Provider.of<PrinterProvider>(context, listen: false);
    
    final fileReceiverService = FileReceiverService(widget.platformService);
    final fileProcessorService = FileProcessorService();
    
    _automaticFileHandler = AutomaticFileHandler(
      platformService: widget.platformService,
      fileReceiverService: fileReceiverService,
      fileProcessorService: fileProcessorService,
      printQueueService: widget.printQueueService,
      printerProvider: printerProvider,
    );
    
    // Start automatic file handling
    _automaticFileHandler.startAutomaticHandling();
  }

  @override
  void dispose() {
    // Stop automatic file handling
    _automaticFileHandler.stopAutomaticHandling();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Initialize services
    final printerDiscoveryService = PrinterDiscoveryService(
      widget.platformService,
      widget.databaseService,
    );

    final fileReceiverService = FileReceiverService(widget.platformService);
    final fileProcessorService = FileProcessorService();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => PrinterProvider(printerDiscoveryService),
        ),
        ChangeNotifierProvider(create: (_) => QueueProvider(widget.printQueueService)),
        ChangeNotifierProvider(
          create: (_) =>
              FileProvider(fileReceiverService, fileProcessorService),
        ),
      ],
      child: MaterialApp(
        title: 'Restaurant Printer',
        theme: ThemeData(
          primarySwatch: Colors.blue,
          visualDensity: VisualDensity.adaptivePlatformDensity,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
