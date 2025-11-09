import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:test/test.dart';

void main() {
  // CRITICAL: Initialize FFI BEFORE any test runs
  databaseFactory = databaseFactoryFfi;

  // Run all test files
  test('run all tests', () async {
    // This file is just a bootstrap
    // Actual tests are in other files
  });
}