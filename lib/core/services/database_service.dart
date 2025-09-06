import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart' hide DatabaseException;

import 'package:restaurant_printer/core/constants/app_constants.dart';
import 'package:restaurant_printer/core/exceptions/printing_exceptions.dart';
import 'package:restaurant_printer/core/models/print_job.dart';
import 'package:restaurant_printer/core/models/printer_config.dart';

class DatabaseService {
  static const _dbName = AppConstants.databaseName;
  static const _jobsTable = 'print_jobs';
  static const _printersTable = 'printers';
  Database? _database;

  Future<void> initialize() async {
    try {
      final dbPath = await getApplicationDocumentsDirectory();
      final path = join(dbPath.path, _dbName);

      _database = await openDatabase(
        path,
        version: AppConstants.databaseVersion,
        onCreate: _createDatabase,
        onUpgrade: _upgradeDatabase,
      );
    } catch (e) {
      throw DatabaseException('Failed to initialize database: $e');
    }
  }

  Future<void> _createDatabase(Database db, int version) async {
    // Create print jobs table
    await db.execute('''
      CREATE TABLE $_jobsTable (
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
      )
    ''');

    // Create printers table
    await db.execute('''
      CREATE TABLE $_printersTable (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        ipAddress TEXT NOT NULL,
        port INTEGER NOT NULL,
        model TEXT NOT NULL,
        isEnabled INTEGER NOT NULL,
        createdAt TEXT NOT NULL,
        lastUsed TEXT
      )
    ''');

    // Index for efficient failed job queries
    await db.execute('''
      CREATE INDEX idx_failed_jobs ON $_jobsTable 
      (isCompleted, retryCount) 
      WHERE isCompleted = 0 AND retryCount < ${AppConstants.maxRetryAttempts}
    ''');

    // Index for active printers
    await db.execute('''
      CREATE INDEX idx_active_printers ON $_printersTable 
      (isEnabled) 
      WHERE isEnabled = 1
    ''');
  }

  Future<void> _upgradeDatabase(
    Database db,
    int oldVersion,
    int newVersion,
  ) async {
    // Handle database upgrades if needed
    if (oldVersion < newVersion) {
      // Add upgrade logic here when schema changes
    }
  }

  // Print job operations
  Future<void> savePrintJob(PrintJob job) async {
    try {
      await _database!.insert(
        _jobsTable,
        jobToMap(job),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DatabaseException('Failed to save print job: $e');
    }
  }

  Future<void> updatePrintJob(PrintJob job) async {
    try {
      await _database!.update(
        _jobsTable,
        jobToMap(job),
        where: 'id = ?',
        whereArgs: [job.id],
      );
    } catch (e) {
      throw DatabaseException('Failed to update print job: $e');
    }
  }

  Future<PrintJob?> getPrintJob(String id) async {
    try {
      final maps = await _database!.query(
        _jobsTable,
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        return mapToJob(maps.first);
      }
      return null;
    } catch (e) {
      throw DatabaseException('Failed to get print job: $e');
    }
  }

  Future<List<PrintJob>> getAllPrintJobs() async {
    try {
      final maps = await _database!.query(
        _jobsTable,
        orderBy: 'createdAt DESC',
      );
      return maps.map((map) => mapToJob(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get all print jobs: $e');
    }
  }

  Future<List<PrintJob>> getFailedJobs() async {
    try {
      final maps = await _database!.query(
        _jobsTable,
        where:
            'isCompleted = 0 AND retryCount < ${AppConstants.maxRetryAttempts}',
        orderBy: 'createdAt ASC',
      );

      return maps.map((map) => mapToJob(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get failed jobs: $e');
    }
  }

  Future<List<PrintJob>> getPendingJobs() async {
    try {
      final maps = await _database!.query(
        _jobsTable,
        where: 'isCompleted = 0',
        orderBy: 'createdAt ASC',
      );

      return maps.map((map) => mapToJob(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get pending jobs: $e');
    }
  }

  Future<void> deletePrintJob(String id) async {
    try {
      await _database!.delete(_jobsTable, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw DatabaseException('Failed to delete print job: $e');
    }
  }

  // Printer configuration operations
  Future<void> savePrinterConfig(PrinterConfig printer) async {
    try {
      await _database!.insert(
        _printersTable,
        printerToMap(printer),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw DatabaseException('Failed to save printer config: $e');
    }
  }

  Future<void> updatePrinterConfig(PrinterConfig printer) async {
    try {
      await _database!.update(
        _printersTable,
        printerToMap(printer),
        where: 'id = ?',
        whereArgs: [printer.id],
      );
    } catch (e) {
      throw DatabaseException('Failed to update printer config: $e');
    }
  }

  Future<PrinterConfig?> getPrinterConfig(String id) async {
    try {
      final maps = await _database!.query(
        _printersTable,
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        return mapToPrinter(maps.first);
      }
      return null;
    } catch (e) {
      throw DatabaseException('Failed to get printer config: $e');
    }
  }

  Future<List<PrinterConfig>> getAllPrinterConfigs() async {
    try {
      final maps = await _database!.query(_printersTable);
      return maps.map((map) => mapToPrinter(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get all printer configs: $e');
    }
  }

  Future<List<PrinterConfig>> getActivePrinterConfigs() async {
    try {
      final maps = await _database!.query(
        _printersTable,
        where: 'isEnabled = 1',
      );
      return maps.map((map) => mapToPrinter(map)).toList();
    } catch (e) {
      throw DatabaseException('Failed to get active printer configs: $e');
    }
  }

  Future<void> deletePrinterConfig(String id) async {
    try {
      await _database!.delete(_printersTable, where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      throw DatabaseException('Failed to delete printer config: $e');
    }
  }

  // Helper methods
  @protected
  Map<String, dynamic> jobToMap(PrintJob job) => {
    'id': job.id,
    'fileName': job.fileName,
    'filePath': job.filePath,
    'fileType': job.fileType.name,
    'targetPrinterIPs': jsonEncode(job.targetPrinterIPs),
    'createdAt': job.createdAt.toIso8601String(),
    'printerStatuses': jsonEncode(
      job.printerStatuses.map((k, v) => MapEntry(k, v.name)),
    ),
    'retryCount': job.retryCount,
    'lastAttempt': job.lastAttempt?.toIso8601String(),
    'isCompleted': job.isCompleted ? 1 : 0,
    'errorMessage': job.errorMessage,
  };

  @protected
  PrintJob mapToJob(Map<String, dynamic> map) => PrintJob(
    id: map['id'],
    fileName: map['fileName'],
    filePath: map['filePath'],
    fileType: FileType.values.byName(map['fileType']),
    targetPrinterIPs: List<String>.from(jsonDecode(map['targetPrinterIPs'])),
    createdAt: DateTime.parse(map['createdAt']),
    printerStatuses: Map<String, PrintStatus>.fromEntries(
      (jsonDecode(map['printerStatuses']) as Map).entries.map(
        (e) => MapEntry(e.key, PrintStatus.values.byName(e.value)),
      ),
    ),
    retryCount: map['retryCount'] ?? 0,
    lastAttempt: map['lastAttempt'] != null
        ? DateTime.parse(map['lastAttempt'])
        : null,
    isCompleted: map['isCompleted'] == 1,
    errorMessage: map['errorMessage'],
  );

  @protected
  Map<String, dynamic> printerToMap(PrinterConfig printer) => {
    'id': printer.id,
    'name': printer.name,
    'ipAddress': printer.ipAddress,
    'port': printer.port,
    'model': printer.model,
    'isEnabled': printer.isEnabled ? 1 : 0,
    'createdAt': printer.createdAt.toIso8601String(),
    'lastUsed': printer.lastUsed?.toIso8601String(),
  };

  @protected
  PrinterConfig mapToPrinter(Map<String, dynamic> map) => PrinterConfig(
    id: map['id'],
    name: map['name'],
    ipAddress: map['ipAddress'],
    port: map['port'],
    model: map['model'],
    isEnabled: map['isEnabled'] == 1,
    createdAt: DateTime.parse(map['createdAt']),
    lastUsed: map['lastUsed'] != null ? DateTime.parse(map['lastUsed']) : null,
  );
}
