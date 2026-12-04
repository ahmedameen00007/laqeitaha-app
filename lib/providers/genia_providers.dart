import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/genia_models.dart';
import '../services/genia_search_service.dart';
import '../services/genia_settings_store.dart';
import 'app_providers.dart';

final geniaSettingsStoreProvider = Provider((ref) => GeniaSettingsStore());

class GeniaSettingsNotifier extends AsyncNotifier<GeniaSettings> {
  @override
  Future<GeniaSettings> build() => ref.read(geniaSettingsStoreProvider).load();
  Future<void> save(GeniaSettings settings) async {
    await ref.read(geniaSettingsStoreProvider).save(settings);
    state = AsyncData(settings);
  }
}

final geniaSettingsProvider =
    AsyncNotifierProvider<GeniaSettingsNotifier, GeniaSettings>(
      GeniaSettingsNotifier.new,
    );
final geniaSearchServiceProvider = Provider((ref) {
  final service = GeniaSearchService();
  ref.onDispose(service.dispose);
  return service;
});

class GeniaSearchNotifier extends AsyncNotifier<GeniaSearchResult?> {
  int _epoch = 0;
  @override
  GeniaSearchResult? build() {
    _epoch++;
    ref.watch(boardControllerProvider.notifier);
    ref.watch(geniaSettingsProvider);
    return null;
  }

  Future<void> search(String description) async {
    if (state.isLoading) return;
    final board = ref.read(boardControllerProvider);
    final epoch = _epoch;
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final settings = await ref.read(geniaSettingsProvider.future);
      return ref
          .read(geniaSearchServiceProvider)
          .search(description, board.reports, board.userId, settings);
    });
    if (ref.mounted && epoch == _epoch) state = result;
  }
}

final geniaSearchProvider =
    AsyncNotifierProvider<GeniaSearchNotifier, GeniaSearchResult?>(
      GeniaSearchNotifier.new,
    );
