import 'package:flutter_riverpod/flutter_riverpod.dart';

mixin AsyncGuard<T> {
  AsyncValue<T> get state;
  set state(AsyncValue<T> newState);
  Ref get ref;

  Future<void> guard(Future<T> Function() action) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(action);
    if (!ref.mounted) return;
    state = result;
  }

  Future<bool> guardSilent(Future<T> Function() action) async {
    final result = await AsyncValue.guard(action);
    if (!ref.mounted) return false;
    state = result;
    return !result.hasError;
  }
}
