// ignore_for_file: unused_import

import 'package:mockito/annotations.dart';
import 'package:restaurant_printer/core/services/database_service.dart';
import 'package:restaurant_printer/core/services/platform_service.dart';
import 'package:sqflite/sqflite.dart';

@GenerateNiceMocks([
  MockSpec<Database>(),
  MockSpec<DatabaseService>(),
  MockSpec<PlatformService>(),
])
import 'mocks.mocks.dart';

void main() {}
