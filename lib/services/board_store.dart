import 'package:laqeitaha/services/json_codec.dart';

import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../models/app_failure.dart';

abstract interface class BoardStore {
  Future<Map<String, dynamic>> load();
  Future<void> save(Map<String, dynamic> value);
}

class FileBoardStore implements BoardStore {
  FileBoardStore({this.directory, String accountId = 'default'})
    : _namespace = accountId == 'default' ? 'local' : 'local-$accountId';
  final String _namespace;
  final Directory? directory;
  Future<File> _file() async => File(
    '${(directory ?? await getApplicationSupportDirectory()).path}/laqeitaha-board-$_namespace-v1.json',
  );
  @override
  Future<Map<String, dynamic>> load() async {
    final file = await _file();
    if (!await file.exists()) return {};
    try {
      return decodeObject(await file.readAsString());
    } on FormatException {
      throw const AppFailure(
        'تعذر قراءة البيانات المحفوظة. احتفظ بالملف وأعد المحاولة؛ لم يتم استبداله.',
      );
    }
  }

  @override
  Future<void> save(Map<String, dynamic> value) async {
    final file = await _file();
    await file.parent.create(recursive: true);
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(jsonEncode(value), flush: true);
    await temp.rename(file.path);
  }
}

class MemoryBoardStore implements BoardStore {
  Map<String, dynamic> data = {};
  @override
  Future<Map<String, dynamic>> load() async => decodeObject(jsonEncode(data));
  @override
  Future<void> save(Map<String, dynamic> value) async {
    data = decodeObject(jsonEncode(value));
  }
}

String newItemId() => const Uuid().v4();
