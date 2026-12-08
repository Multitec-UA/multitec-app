import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/database/openers/sembast_io_opener.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;

  setUp(() => dir = Directory.systemTemp.createTempSync('sembast_io_opener'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('opens the database inside the directory it is given, '
      'without the path_provider plugin', () async {
    final opener = SembastIoOpener(documentsDirectory: () async => dir);

    final db = await opener.open('mt.db');
    await db.close();

    expect(db.path, p.join(dir.path, 'mt.db'));
    expect(File(p.join(dir.path, 'mt.db')).existsSync(), isTrue);
  });
}
