import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_failure.dart';

/// SharedPreferences owns small, non-sensitive presentation settings only.
/// Ownership evidence stays in private app files. Personal AI keys use secure storage.
class PreferencesRepository {
  PreferencesRepository({String accountId = 'default'})
    : key =
          'laqeitaha_preferences:local${accountId == 'default' ? '' : ':$accountId'}';
  final String key;
  Future<Map<String, dynamic>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    if (raw == null) return {};
    try {
      return Map<String, dynamic>.from(jsonDecode(raw) as Map);
    } catch (_) {
      throw const AppFailure('تعذر قراءة تفضيلات الجهاز المحفوظة.');
    }
  }

  Future<void> save({
    required bool dark,
    required Set<String> bookmarks,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = await prefs.setString(
      key,
      jsonEncode({'dark': dark, 'bookmarks': bookmarks.toList()}),
    );
    if (!saved) {
      throw const AppFailure('تعذر حفظ المظهر والمحفوظات. أعد المحاولة.');
    }
  }
}
