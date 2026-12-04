import 'package:laqeitaha/widgets/common.dart';

import '../widgets/match_card.dart';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../providers/board_controller.dart';
import '../theme/app_theme.dart';
import '../models/board_models.dart';
import '../app/navigation.dart';

class MatchesScreen extends StatelessWidget {
  const MatchesScreen(this.c, {super.key});
  final LaqeitahaController c;
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: c.refresh,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
      children: [
        FilledButton.icon(
          onPressed: () => context.push('/ai-search'),
          icon: const Icon(Icons.auto_awesome),
          label: const Text('اوصفها لـGenia — بحث ذكي'),
        ),
        const SizedBox(height: 16),
        const Text(
          'يمكن تكون هي ✨',
          style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'بنقارن بلاغاتك بالبلاغات المقابلة. التشابه يساعدك تدور؛ مش إثبات للملكية.',
          style: TextStyle(
            height: 1.8,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 18),
        SoftCard(
          child: Row(
            children: [
              const Icon(Icons.hub_outlined, color: petrol),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'مطابقة محلية: النوع والوصف والمكان والوقت',
                  style: const TextStyle(fontSize: 12, height: 1.7),
                ),
              ),
            ],
          ),
        ),
        if (c.matches.isEmpty)
          EmptyBoard(
            title: c.mine.isEmpty
                ? 'خلّينا نعرف إيه اللي ضاع'
                : 'لسه مفيش تطابق مناسب',
            body: c.mine.isEmpty ? 'أضف بلاغًا عشان نقارنه بالموجودات.' : 'هنعرض هنا أي بلاغ مقابل قريب من مواصفات غرضك. حدّث الصفحة لمراجعة الجديد.',
            action: c.mine.isEmpty
                ? () => composeReport(context, c, kind: ReportKind.lost)
                : null,
            label: 'أضف بلاغ مفقود',
          ),
        for (final match in c.matches)
          if (c.report(match.targetId) != null) ...[
            const SizedBox(height: 16),
            MatchCard(c, match),
          ],
      ],
    ),
  );
}
