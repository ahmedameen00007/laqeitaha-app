import 'package:laqeitaha/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../models/board_models.dart';
import '../app/navigation.dart';

class OwnReportCard extends StatelessWidget {
  const OwnReportCard(this.c, this.r, {super.key});
  final LaqeitahaController c;
  final ItemReport r;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 14),
    child: SoftCard(
      child: InkWell(
        onTap: () => openReport(context, c, r.id),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  categoryIcon(r.category),
                  size: 30,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    r.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                StatusPill(r.statusLabel, found: r.status != 'closed'),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '${r.kindLabel} • ${r.place} • ${shortDate(r.eventDate)}',
              style: const TextStyle(fontSize: 12),
            ),
            if (c.claims.any((cl) => cl.reportId == r.id))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${c.claims.where((cl) => cl.reportId == r.id).length} طلب استلام',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
