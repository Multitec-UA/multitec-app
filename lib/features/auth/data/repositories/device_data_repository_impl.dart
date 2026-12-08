import 'package:multiple_result/multiple_result.dart';
import 'package:multitec_app/core/database/db_stores.dart';
import 'package:multitec_app/core/database/local_database.dart';
import 'package:multitec_app/core/exceptions/failure.dart';
import 'package:multitec_app/core/exceptions/guard.dart';
import 'package:multitec_app/features/auth/domain/repositories/device_data_repository.dart';

/// Clears the local database stores a member's data lives in, and the member
/// API answers kept for when the API cannot be reached.
class DeviceDataRepositoryImpl implements DeviceDataRepository {
  /// [clearApiCache] empties the member API's HTTP cache; the composition
  /// root passes it so this layer never builds the cache itself.
  const DeviceDataRepositoryImpl(
    this._db, {
    Future<void> Function()? clearApiCache,
  }) : _clearApiCache = clearApiCache;

  final LocalDatabase _db;
  final Future<void> Function()? _clearApiCache;

  @override
  Future<Result<Unit, Failure>> clear() {
    return guardAsync<Unit>(() async {
      // Both run even when one fails; the first failure is reported.
      await Future.wait([_clearStores(), _clearCache()]);
      return unit;
    }, hint: 'DeviceDataRepository.clear');
  }

  Future<void> _clearCache() async => _clearApiCache?.call();

  Future<void> _clearStores() async {
    for (final store in DbStores.all) {
      await _db.clear(store);
    }
  }
}
