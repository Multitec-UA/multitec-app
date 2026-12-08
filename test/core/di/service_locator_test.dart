import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/di/service_locator.dart';
import 'package:multitec_app/core/preferences/local_storage_keys.dart';
import 'package:multitec_app/features/settings/data/datasources/settings_local_datasource.dart';
import 'package:multitec_app/features/settings/data/repositories/settings_repository_impl.dart';
import 'package:multitec_app/features/settings/presentation/cubits/locale_cubit.dart';

import '../../helpers/pump_mt.dart';

void main() {
  group('the language the API client sends', () {
    late MemoryStorage storage;
    late SettingsRepositoryImpl settings;
    late LocaleCubit locale;

    setUp(() {
      storage = MemoryStorage();
      settings = SettingsRepositoryImpl(SettingsLocalDataSource(storage));
      locale = LocaleCubit(settings);
    });

    tearDown(() => locale.close());

    test('is Spanish until the member chooses', () {
      expect(apiLanguageCode(settings), 'es');
    });

    test('is the saved language once the app has read it', () async {
      storage.data[LocalStorageKeys.locale] = 'en';
      await locale.init();
      expect(apiLanguageCode(settings), 'en');
    });

    test('follows an in-app change at once, before it is saved', () {
      // Not awaited: the reload the switch triggers must already ask in the
      // new language.
      locale.setLocale(const Locale('en'));
      expect(apiLanguageCode(settings), 'en');
    });
  });
}
