import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/device_account.dart';
import '../services/board_store.dart';
import '../models/app_failure.dart';

class AccountsNotifier extends AsyncNotifier<AccountSelection> {
  static const _key = 'laqeitaha_accounts:local';

  @override
  Future<AccountSelection> build() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_key);
    if (raw == null) {
      return const AccountSelection([
        DeviceAccount('default', 'الحساب الأساسي'),
      ], 'default');
    }
    try {
      final json = jsonDecode(raw) as Map;
      final accounts = (json['accounts'] as List)
          .map(
            (a) => DeviceAccount.fromJson(Map<String, dynamic>.from(a as Map)),
          )
          .toList();
      final active = json['active'] as String;
      if (accounts.isEmpty || !accounts.any((a) => a.id == active)) {
        throw const FormatException();
      }
      return AccountSelection(accounts, active);
    } catch (_) {
      throw const AppFailure('تعذر قراءة حسابات الجهاز. أعد المحاولة.');
    }
  }

  Future<void> select(String id) async {
    final current = state.requireValue;
    if (!current.accounts.any((a) => a.id == id)) {
      throw const AppFailure('الحساب غير متاح.');
    }
    await _save(AccountSelection(current.accounts, id));
  }

  Future<void> create(String label) async {
    final current = state.requireValue;
    if (label.trim().isEmpty || label.trim().length > 50) {
      throw const AppFailure('اكتب اسمًا للحساب من 1 إلى 50 حرفًا.');
    }
    if (current.accounts.length >= 10) {
      throw const AppFailure('الحد الأقصى 10 حسابات تجربة.');
    }
    final account = DeviceAccount(newItemId(), label.trim());
    await _save(AccountSelection([...current.accounts, account], account.id));
  }

  Future<void> _save(AccountSelection selection) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(
      _key,
      jsonEncode({
        'accounts': selection.accounts.map((a) => a.toJson()).toList(),
        'active': selection.activeId,
      }),
    );
    if (!saved) throw const AppFailure('تعذر حفظ الحساب المختار.');
    state = AsyncData(selection);
  }
}

final accountsProvider =
    AsyncNotifierProvider<AccountsNotifier, AccountSelection>(
      AccountsNotifier.new,
    );
