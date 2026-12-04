import 'package:laqeitaha/services/json_codec.dart';
import 'package:laqeitaha/data/demo_reports.dart';
import 'package:laqeitaha/services/text_matching.dart';

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/board_models.dart';
import '../services/board_store.dart';
import '../services/preferences_repository.dart';
import '../models/app_failure.dart';

class LaqeitahaController extends ChangeNotifier {
  LaqeitahaController({
    BoardStore? store,
    PreferencesRepository? preferences,
    this.initialName,
  }) : store = store ?? FileBoardStore(),
       preferences = preferences ?? PreferencesRepository();
  final BoardStore store;
  final PreferencesRepository preferences;
  final String? initialName;
  String userId = '', name = '', campus = 'جامعتي';
  bool ready = false, busy = false, dark = false, onboarding = true;
  String? error;
  List<ItemReport> reports = [];
  List<OwnershipClaim> _claims = [];

  /// Each profile sees only its own claims or claims on its reports.
  List<OwnershipClaim> get claims => _claims
      .where(
        (claim) =>
            claim.claimantId == userId ||
            report(claim.reportId)?.ownerId == userId,
      )
      .toList();
  set claims(List<OwnershipClaim> value) => _claims = value;
  Set<String> bookmarks = {}, seen = {};
  Map<String, dynamic>? draft;
  Map<String, String> privateDetails = {};
  List<ItemMatch> matches = [];
  bool _disposed = false;
  bool _initializing = false;
  List<ItemReport> get mine =>
      reports.where((r) => r.ownerId == userId).toList();
  int get unread =>
      matches.where((m) => !seen.contains(m.key)).length +
      _claims
          .where(
            (c) =>
                !seen.contains('claim:${c.id}:${c.status}') &&
                (c.claimantId == userId ||
                    report(c.reportId)?.ownerId == userId),
          )
          .length;
  ItemReport? report(String id) => reports.where((r) => r.id == id).firstOrNull;
  void _emit() {
    if (!_disposed) notifyListeners();
  }

  Map<String, dynamic> _snapshot() => {
    'version': 1,
    'user_id': userId,
    'name': name,
    'campus': campus,
    'dark': dark,
    'onboarding': onboarding,
    'bookmarks': bookmarks.toList(),
    'seen': seen.toList(),
    'draft': draft,
    'private_details': privateDetails,
    'reports': reports.map((r) => r.toJson()).toList(),
    'claims': _claims.map((c) => c.toJson()).toList(),
  };
  Map<String, dynamic> _boardSnapshot() =>
      Map<String, dynamic>.from(_snapshot())
        ..remove('dark')
        ..remove('bookmarks');
  void _restore(Map<String, dynamic> value) {
    userId = value['user_id'] as String? ?? newItemId();
    name = value['name'] as String? ?? '';
    campus = value['campus'] as String? ?? 'جامعتي';
    onboarding = value['onboarding'] != false;
    dark = value['dark'] == true;
    bookmarks = (value['bookmarks'] as List? ?? []).cast<String>().toSet();
    seen = (value['seen'] as List? ?? []).cast<String>().toSet();
    draft = value['draft'] as Map<String, dynamic>?;
    privateDetails = Map<String, String>.from(
      value['private_details'] as Map? ?? {},
    );

    reports = (value['reports'] as List? ?? [])
        .map((j) => ItemReport.fromJson(Map<String, dynamic>.from(j as Map)))
        .toList();
    _claims = (value['claims'] as List? ?? [])
        .map(
          (j) => OwnershipClaim.fromJson(Map<String, dynamic>.from(j as Map)),
        )
        .toList();
  }

  Future<void> initialize() async {
    if (_initializing) {
      return;
    }
    _initializing = true;
    error = null;
    try {
      _restore(await store.load());
      if (name.isEmpty && initialName != null) name = initialName!;
      final settings = await preferences.load();
      if (settings['dark'] is bool) dark = settings['dark'] as bool;
      if (settings['bookmarks'] is List) {
        bookmarks = (settings['bookmarks'] as List).cast<String>().toSet();
      }
      await _reload();
      await store.save(_boardSnapshot());
      await preferences.save(dark: dark, bookmarks: bookmarks);
      ready = true;
    } catch (e) {
      error = _message(e);
    }
    _initializing = false;
    _emit();
  }

  String _message(Object error) => error is AppFailure
      ? error.message
      : 'تعذر حفظ أو تحميل البيانات. أعد المحاولة.';
  Future<bool> _mutate(
    Future<void> Function() action, {
    bool reload = true,
  }) async {
    if (busy || !ready) return false;
    final before = jsonEncode(_snapshot());
    busy = true;
    error = null;
    _emit();
    try {
      await action();
      if (reload) await _reload();
      await store.save(_boardSnapshot());
      await preferences.save(dark: dark, bookmarks: bookmarks);
      return true;
    } catch (e) {
      _restore(decodeObject(before));
      matches = rankMatches(reports, userId);
      error = _message(e);
      return false;
    } finally {
      busy = false;
      _emit();
    }
  }

  Future<void> _reload() async {
    reports.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    _claims.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    matches = rankMatches(reports, userId);
  }

  Future<bool> refresh() => _mutate(() async {});
  Future<bool> finishWelcome(String value, String university) =>
      _mutate(() async {
        if (value.trim().isEmpty ||
            value.trim().length > 50 ||
            university.trim().isEmpty ||
            university.trim().length > 80) {
          throw const AppFailure('اكتب اسمك واسم الجامعة بشكل صحيح.');
        }
        name = value.trim();
        campus = university.trim();
        onboarding = false;
      });
  Future<bool> setDark(bool value) => _mutate(() async {
    dark = value;
  }, reload: false);
  Future<bool> bookmark(String id) => _mutate(() async {
    if (!bookmarks.add(id)) bookmarks.remove(id);
  }, reload: false);
  Future<bool> saveDraft(Map<String, dynamic>? value) => _mutate(() async {
    draft = value;
  }, reload: false);
  Future<bool> loadExamples() => _mutate(() async {
    reports.removeWhere((r) => r.isSample);
    reports.addAll(sampleReports());
  });
  Future<bool> removeExamples() => _mutate(() async {
    final ids = reports.where((r) => r.isSample).map((r) => r.id).toSet();
    reports.removeWhere((r) => r.isSample);
    _claims.removeWhere((c) => ids.contains(c.reportId));
  });
  Future<bool> publish(ItemReport value, String privateDetail) =>
      _mutate(() async {
        if (value.title.trim().length < 3 ||
            value.description.trim().length < 10 ||
            value.title.length > 100 ||
            value.description.length > 2000 ||
            value.place.isEmpty ||
            value.eventDate.isAfter(DateTime.now()) ||
            (value.kind == ReportKind.found &&
                (value.question.trim().length < 8 ||
                    privateDetail.trim().length < 3))) {
          throw const AppFailure(
            'راجع بيانات البلاغ وسؤال التحقق والعلامة السرية.',
          );
        }
        if (value.ownerId != userId) {
          throw const AppFailure('هذا البلاغ لا يخص الحساب الحالي.');
        }
        if (!reports.any((r) => r.id == value.id)) {
          reports.insert(0, value);
          privateDetails[value.id] = privateDetail;
        }
        draft = null;
      });
  Future<bool> claim(
    String reportId,
    String answer,
    String contact, {
    String? attemptId,
  }) => _mutate(() async {
    final item = report(reportId);
    if (item == null ||
        !item.open ||
        item.kind != ReportKind.found ||
        item.ownerId == userId) {
      throw const AppFailure('لا يمكن إرسال طلب استلام لهذا البلاغ.');
    }
    if (answer.trim().length < 8 ||
        contact.trim().length < 5 ||
        answer.length > 1500 ||
        contact.length > 150) {
      throw const AppFailure('اكتب دليل ملكية واضح ووسيلة تواصل صالحة.');
    }
    if (_claims.any(
      (c) =>
          c.reportId == reportId &&
          c.claimantId == userId &&
          c.status != 'rejected',
    )) {
      throw const AppFailure('لديك طلب لهذا البلاغ بالفعل.');
    }

    _claims.add(
      OwnershipClaim(
        id: attemptId ?? newItemId(),
        reportId: reportId,
        claimantId: userId,
        claimantName: name,
        answer: answer.trim(),
        contact: contact.trim(),
        createdAt: DateTime.now(),
      ),
    );
  });
  Future<bool> review(
    OwnershipClaim claim,
    bool approve,
    String message,
  ) => _mutate(() async {
    final item = report(claim.reportId);
    if (item?.ownerId != userId || !item!.open || claim.status != 'pending') {
      throw const AppFailure('الطلب لم يعد قابلًا للمراجعة.');
    }
    if (approve && message.trim().length < 8) {
      throw const AppFailure('حدد مكانًا عامًا ووقتًا مناسبًا للتسليم.');
    }

    _claims = [
      for (final c in _claims)
        c.id == claim.id
            ? c.withStatus(approve ? 'approved' : 'rejected', message.trim())
            : c,
    ];
    if (approve) {
      reports = [
        for (final r in reports) r.id == item.id ? r.withStatus('reserved') : r,
      ];
    }
  });
  Future<bool> closeReport(String id, String status) => _mutate(() async {
    final item = report(id);
    if (item?.ownerId != userId ||
        !['open', 'reserved'].contains(item?.status) ||
        !['returned', 'closed'].contains(status)) {
      throw const AppFailure('لا يمكن تغيير حالة هذا البلاغ.');
    }

    reports = [for (final r in reports) r.id == id ? r.withStatus(status) : r];
    _claims = [
      for (final c in _claims)
        c.reportId != id
            ? c
            : c.withStatus(
                c.status == 'approved' && status == 'returned'
                    ? 'returned'
                    : 'closed',
                c.message,
              ),
    ];
  });
  Future<bool> readNotifications() => _mutate(() async {
    seen.addAll(matches.map((m) => m.key));
    seen.addAll(claims.map((c) => 'claim:${c.id}:${c.status}'));
  }, reload: false);
  Future<String> privateDetail(String id) async {
    if (report(id)?.ownerId != userId) {
      throw const AppFailure('غير مسموح.');
    }

    return privateDetails[id] ?? '';
  }

  void clearError() {
    error = null;
    _emit();
  }

  @override
  void dispose() {
    if (_disposed) return;
    _disposed = true;
    super.dispose();
  }
}
