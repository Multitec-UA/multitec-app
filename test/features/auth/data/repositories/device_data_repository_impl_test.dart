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
    await DeviceDataRepositoryImpl(db).clear();
    for (final store in DbStores.all) {
      verify(() => db.clear(store)).called(1);
    }
    expect(DbStores.all, contains(DbStores.joinedScheduleItems));
  });
}
