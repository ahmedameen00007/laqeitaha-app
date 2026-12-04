import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/genia_models.dart';
import '../models/app_failure.dart';

class GeniaSettingsStore {
  GeniaSettingsStore({
    Future<String?> Function()? read,
    Future<void> Function(String)? write,
  }) : _read = read ?? (() => const FlutterSecureStorage().read(key: _key)),
       _write =
           write ??
           ((value) =>
               const FlutterSecureStorage().write(key: _key, value: value));
  static const _key = 'laqeitaha_genia_personal_v1';
  final Future<String?> Function() _read;
  final Future<void> Function(String) _write;

  Future<GeniaSettings> load() async {
    try {
      final raw = await _read();
      if (raw == null) return const GeniaSettings();
      return GeniaSettings.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    } catch (_) {
      throw const AppFailure('تعذر قراءة إعداد Genia المحفوظ على الجهاز.');
    }
  }

  Future<void> save(GeniaSettings settings) async {
    if (settings.model != defaultGeniaModel ||
        settings.credentials.length > 3 ||
        settings.credentials.any(
          (c) =>
              c.key.trim().length < 10 ||
              !RegExp(r'^[a-zA-Z0-9._-]{1,100}$').hasMatch(c.project),
        ) ||
        settings.credentials.map((c) => c.key).toSet().length !=
            settings.credentials.length) {
      throw const AppFailure(
        'راجع اسم النموذج والمفاتيح ومعرّفات مشاريع Google.',
      );
    }
    try {
      await _write(jsonEncode(settings.toJson()));
    } catch (_) {
      throw const AppFailure('تعذر حفظ المفاتيح في المخزن الآمن.');
    }
  }
}
