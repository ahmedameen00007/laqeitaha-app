import 'board_store.dart';

/// One atomic local board shared by device profiles, with separate personal
/// drafts/identity. This is a simulator on one device, not secure multi-user auth.
class AccountBoardStore implements BoardStore {
  AccountBoardStore(this.shared, this.accountId);
  final BoardStore shared;
  final String accountId;
  static const _boardKeys = ['reports', 'claims', 'private_details'];

  @override
  Future<Map<String, dynamic>> load() async {
    final root = await shared.load();
    final profiles = root['local_profiles'] as Map? ?? {};
    final personal =
        profiles[accountId] as Map? ??
        (accountId == 'default' ? root : <String, dynamic>{});
    return {
      ...Map<String, dynamic>.from(personal),
      for (final key in _boardKeys)
        if (root.containsKey(key)) key: root[key],
    }..remove('local_profiles');
  }

  @override
  Future<void> save(Map<String, dynamic> value) async {
    final root = await shared.load();
    final profiles = Map<String, dynamic>.from(
      root['local_profiles'] as Map? ?? {},
    );
    // Preserve the original profile before the first account switch.
    if (!profiles.containsKey('default') && root.containsKey('user_id')) {
      profiles['default'] = Map<String, dynamic>.from(root)
        ..removeWhere(
          (key, _) => _boardKeys.contains(key) || key == 'local_profiles',
        );
    }
    profiles[accountId] = Map<String, dynamic>.from(value)
      ..removeWhere((key, _) => _boardKeys.contains(key));
    await shared.save({
      ...root,
      for (final key in _boardKeys) key: value[key],
      'local_profiles': profiles,
    });
  }
}
