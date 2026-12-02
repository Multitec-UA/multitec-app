import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:multitec_app/core/database/db_stores.dart';
import 'package:multitec_app/core/database/local_database.dart';
import 'package:multitec_app/features/auth/data/repositories/device_data_repository_impl.dart';

class _MockDb extends Mock implements LocalDatabase {}

void main() {
  test('clearing the device data empties every member store', () async {
    final db = _MockDb();
    when(() => db.clear(any())).thenAnswer((_) async {});
    final result = await DeviceDataRepositoryImpl(db).clear();
    expect(result.isSuccess(), isTrue);
    for (final store in DbStores.all) {
      verify(() => db.clear(store)).called(1);
    }
    expect(DbStores.all, contains(DbStores.joinedScheduleItems));
  });

  test('a store that cannot be cleared comes back as a failure', () async {
    final db = _MockDb();
    when(() => db.clear(any())).thenThrow(const FileSystemException('disk'));
    final result = await DeviceDataRepositoryImpl(db).clear();
    expect(result.isError(), isTrue);
  });
}
