import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import 'board_controller.dart';
import '../services/board_store.dart';
import '../services/preferences_repository.dart';
import '../services/account_board_store.dart';
import 'account_providers.dart';

final boardStoreProvider = Provider<BoardStore>(
  (ref) => AccountBoardStore(
    FileBoardStore(),
    ref.watch(accountsProvider).requireValue.activeId,
  ),
);
final preferencesRepositoryProvider = Provider<PreferencesRepository>(
  (ref) => PreferencesRepository(
    accountId: ref.watch(accountsProvider).requireValue.activeId,
  ),
);
final boardControllerProvider = ChangeNotifierProvider<LaqeitahaController>(
  (ref) => LaqeitahaController(
    store: ref.watch(boardStoreProvider),
    preferences: ref.watch(preferencesRepositoryProvider),
    initialName: ref.watch(accountsProvider).requireValue.activeId == 'default'
        ? null
        : ref.watch(accountsProvider).requireValue.active.label,
  ),
);
final bootstrapProvider = FutureProvider<void>((ref) async {
  final controller = ref.watch(boardControllerProvider.notifier);
  if (!controller.ready) await controller.initialize();
});
