import 'dart:io';

import 'package:multitec_app/core/database/openers/sembast_opener.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sembast/sembast_io.dart';

/// Opens the database file in the app's documents folder (Android, iOS).
class SembastIoOpener implements SembastOpener {
  /// [documentsDirectory] is the plugin seam: tests pass a temporary folder
  /// instead of calling `path_provider` through its platform channel.
  SembastIoOpener({Future<Directory> Function()? documentsDirectory})
    : _documentsDirectory =
          documentsDirectory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _documentsDirectory;

  @override
  Future<Database> open(String dbName) async {
    final dir = await _documentsDirectory();
    final dbPath = join(dir.path, dbName);
    return databaseFactoryIo.openDatabase(dbPath);
  }
}
