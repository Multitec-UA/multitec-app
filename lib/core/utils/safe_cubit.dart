import 'package:flutter/foundation.dart' show protected;
import 'package:flutter_bloc/flutter_bloc.dart';

abstract class SafeCubit<State> extends Cubit<State> {
  SafeCubit(super.initialState);

  /// Counts the loads started; only the newest may emit its result.
  int _generation = 0;

  @override
  void emit(State state) {
    if (!isClosed) {
      super.emit(state);
    }
  }

  /// Starts a load that may overlap another (a refresh while one runs, a
  /// reload after a language switch). Keep the number it returns and check
  /// it with [isLatestRun] before emitting the result.
  @protected
  int startRun() => ++_generation;

  /// False once a newer load has started: the result of [run] is stale and
  /// must be dropped, so an older answer never replaces a newer one.
  @protected
  bool isLatestRun(int run) => run == _generation;
}
