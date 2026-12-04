import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    if (kDebugMode) {
      FlutterError.presentError(details);
    } else {
      debugPrint('LAQEITAHA_ERROR ${details.exception.runtimeType}');
    }
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    if (kDebugMode) {
      debugPrint('LAQEITAHA_ASYNC_ERROR ${error.runtimeType}');
    } else {
      debugPrint('LAQEITAHA_ASYNC_ERROR ${error.runtimeType}');
    }
    return true;
  };
  if (kReleaseMode) {
    ErrorWidget.builder = (_) => const Material(
      child: Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Icon(Icons.error_outline, size: 32),
        ),
      ),
    );
  }
  await Future.wait([
    initializeDateFormatting('en'),
    initializeDateFormatting('ar'),
  ]);
  runApp(const LaqeitahaApp());
}
