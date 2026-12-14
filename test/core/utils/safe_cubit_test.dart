import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:multitec_app/core/utils/safe_cubit.dart';

/// Loads whatever the next completer gives, like a screen cubit.
class _Loader extends SafeCubit<String> {
  _Loader() : super('');

  Future<void> load(Future<String> answer) async {
    final run = startRun();
    final value = await answer;
    if (isLatestRun(run)) emit(value);
  }
}

void main() {
  test('a load that ends after a newer one is dropped', () async {
    final cubit = _Loader();
    final old = Completer<String>();
    final fresh = Completer<String>();

    final first = cubit.load(old.future);
    final second = cubit.load(fresh.future);
    fresh.complete('fresh');
    await second;
    old.complete('old');
    await first;

    expect(cubit.state, 'fresh');
    await cubit.close();
  });

  test('the latest load is kept when loads end in order', () async {
    final cubit = _Loader();
    await cubit.load(Future.value('a'));
    await cubit.load(Future.value('b'));
    expect(cubit.state, 'b');
    await cubit.close();
  });
}
