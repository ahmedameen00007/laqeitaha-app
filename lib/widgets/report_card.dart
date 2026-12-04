import 'package:laqeitaha/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../theme/app_theme.dart';
import '../models/board_models.dart';
import '../app/navigation.dart';

class ReportCard extends StatelessWidget {
  const ReportCard(this.c, this.item, {super.key});
  final LaqeitahaController c;
  final ItemReport item;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(
        color: Theme.of(context).colorScheme.outlineVariant
            .withValues(alpha: .5),
      ),
    ),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: () => openReport(context, c, item.id),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              ItemArt(item, height: 132),
              PositionedDirectional(
                top: 10,
                start: 10,
                child: StatusPill(
                  item.kindLabel,
                  found: item.kind == ReportKind.found,
                ),
              ),
              PositionedDirectional(
                bottom: 3,
                end: 3,
                child: IconButton(
                  tooltip: c.bookmarks.contains(item.id)
                      ? 'إلغاء الحفظ'
                      : 'حفظ البلاغ',
                  style: IconButton.styleFrom(
                    backgroundColor: heroForeground.withValues(alpha: .88),
                    foregroundColor: petrol,
                  ),
                  onPressed: c.busy ? null : () => c.bookmark(item.id),
                  icon: Icon(
                    c.bookmarks.contains(item.id)
                        ? Icons.bookmark
                        : Icons.bookmark_border,
                    size: 19,
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (item.isSample)
                    const Text(
                      'بيانات عرض تجريبية',
                      style: TextStyle(fontSize: 9, color: sampleLabel),
                    ),
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          item.place,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    shortDate(item.eventDate),
                    style: TextStyle(
                      fontSize: 10,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
