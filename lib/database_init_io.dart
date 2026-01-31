// Implementation for non-web platforms
import 'dart:io' show Platform;
import 'package:sqflite_common_ffi/sqflite_ffi.dart' as ffi;

void initializeDatabase() {
  // Initialize FFI for desktop platforms only
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    ffi.databaseFactory = ffi.databaseFactoryFfi;
  }
  // Mobile platforms (Android/iOS) use standard sqflite, no initialization needed
}
