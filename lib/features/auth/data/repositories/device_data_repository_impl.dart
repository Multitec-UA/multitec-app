import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/database/db_stores.dart';
import 'package:multitec_app/core/database/local_database.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/features/auth/domain/repositories/device_data_repository.dart';

/// Clears the local database stores a member's data lives in.
class DeviceDataRepositoryImpl implements DeviceDataRepository {
  const DeviceDataRepositoryImpl(this._db);

  final LocalDatabase _db;

  @override
  Future<Result<Unit, Failure>> clear() {
    return guardAsync<Unit>(() async {
      for (final store in DbStores.all) {
        await _db.clear(store);
      }
      return unit;
    }, hint: 'DeviceDataRepository.clear');
  }
}
