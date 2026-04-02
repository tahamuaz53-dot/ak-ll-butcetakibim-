import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract class AsyncListController<T> extends StateNotifier<AsyncValue<List<T>>> {
  AsyncListController() : super(const AsyncValue.loading());

  @protected
  Future<List<T>> load();

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final items = await load();
      state = AsyncValue.data(items);
    } catch (e, st) {
      debugPrint('Failed to load list: $e');
      state = AsyncValue.error(e, st);
    }
  }
}
