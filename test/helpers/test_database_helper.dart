import 'dart:io';

import 'package:sqflite_common_ffi/sqflite_ffi.dart' as sqflite_ffi;
import 'package:sqflite/sqflite.dart' as sqflite;

/// Initialize sqflite for testing
Future<void> setupTestDatabase() async {
  // Initialize FFI for testing
  sqflite_ffi.sqfliteFfiInit();
  
  // Set database factory to use ffi
  sqflite.databaseFactory = sqflite_ffi.databaseFactoryFfi;
  
  // Create test directory if it doesn't exist
  final dbPath = 'test/databases';
  await Directory(dbPath).create(recursive: true);
  
  // Configure test database settings
  sqflite.databaseFactory.setDatabasesPath(dbPath);
}
