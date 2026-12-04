import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../models/board_models.dart';
import 'report_card.dart';

/// A bounded preview inside the parent's scroll view; more items are revealed
/// explicitly instead of eagerly building the entire campus board.
class ReportGrid extends StatelessWidget {
  const ReportGrid(this.controller, this.items, {super.key});
  final LaqeitahaController controller;
  final List<ItemReport> items;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => GridView.builder(
      shrinkWrap: true,
      primary: false,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: constraints.maxWidth >= 750
            ? 3
            : constraints.maxWidth >= 330
            ? 2
            : 1,
        mainAxisExtent: MediaQuery.textScalerOf(context).scale(1) > 1.3
            ? 330
            : 285,
        mainAxisSpacing: 14,
        crossAxisSpacing: 14,
      ),
      itemBuilder: (context, index) => ReportCard(controller, items[index]),
    ),
  );
}
