import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:multitec_app/core/preferences/local_storage.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';

class NotificationPrefs {
  const NotificationPrefs({
    this.charges = true,
    this.events = true,
    this.claude = false,
  });

  final bool charges;
  final bool events;
  final bool claude;
}

/// The three notification switches of Yo. Phase B sends them to
/// `PUT /v1/me/prefs`; for now they stay on the device.
class NotificationPrefsCubit extends Cubit<NotificationPrefs> {
  NotificationPrefsCubit([this._storage]) : super(const NotificationPrefs());

  final LocalStorageService? _storage;

  Future<void> init() async {
    Future<bool?> read(String k) async {
      final v = await _storage?.getData(k);
      return v == null ? null : v == '1';
    }

    emit(
      NotificationPrefs(
        charges: await read(LocalStorageKeys.notifyCharges) ?? true,
        events: await read(LocalStorageKeys.notifyEvents) ?? true,
        claude: await read(LocalStorageKeys.notifyClaude) ?? false,
      ),
    );
  }

  Future<void> set({bool? charges, bool? events, bool? claude}) async {
    final next = NotificationPrefs(
      charges: charges ?? state.charges,
      events: events ?? state.events,
      claude: claude ?? state.claude,
    );
    emit(next);
    await _storage?.saveData(
      LocalStorageKeys.notifyCharges,
      next.charges ? '1' : '0',
    );
    await _storage?.saveData(
      LocalStorageKeys.notifyEvents,
      next.events ? '1' : '0',
    );
    await _storage?.saveData(
      LocalStorageKeys.notifyClaude,
      next.claude ? '1' : '0',
    );
  }
}
