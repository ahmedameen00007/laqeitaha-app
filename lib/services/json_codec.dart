import 'dart:convert';

Map<String, dynamic> decodeObject(String value) =>
    jsonDecode(value) as Map<String, dynamic>;
