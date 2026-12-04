import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../models/board_models.dart';

void openReport(
  BuildContext context,
  LaqeitahaController controller,
  String id,
) => context.push('/reports/${Uri.encodeComponent(id)}');
Future<void> composeReport(
  BuildContext context,
  LaqeitahaController controller, {
  ReportKind? kind,
}) => context.push<void>(
  Uri(
    path: '/publish',
    queryParameters: kind == null ? null : {'kind': kind.name},
  ).toString(),
);
