import 'package:hive_flutter/hive_flutter.dart';

/// Local-only persistence. Do not store patient-identifiable information.
abstract final class LocalStore {
  static Future<void> initialize() => Hive.initFlutter();
  static Future<Box<Map>> openRecords(String name) => Hive.openBox<Map>(name);
}

