import 'package:laqeitaha/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../models/board_models.dart';
import '../app/navigation.dart';

class MatchCard extends StatelessWidget {
  const MatchCard(this.c, this.match, {super.key});
  final LaqeitahaController c;
  final ItemMatch match;
  @override
  Widget build(BuildContext context) => SoftCard(
    padding: EdgeInsets.zero,
    child: InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: () => openReport(context, c, match.targetId),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            child: ItemArt(c.report(match.targetId)!, height: 150),
          ),
          _description(context),
        ],
      ),
    ),
  );
  Widget _description(BuildContext context) => Padding(
    padding: const EdgeInsets.all(18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StatusPill(match.ai ? 'اقتراح AI' : 'تشابه في المواصفات'),
        const SizedBox(height: 10),
        Text(
          c.report(match.targetId)!.title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
        Text(
          'مقابل بلاغك: ${c.report(match.sourceId)?.title ?? ''}',
          style: const TextStyle(fontSize: 12),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final reason in match.reasons)
              Chip(label: Text(reason, style: const TextStyle(fontSize: 11))),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          '${c.report(match.targetId)!.place} • ${shortDate(c.report(match.targetId)!.eventDate)}',
          style: const TextStyle(fontSize: 12),
        ),
      ],
    ),
  );
}
