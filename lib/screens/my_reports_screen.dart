import 'package:laqeitaha/widgets/common.dart';

import '../widgets/submitted_claim_card.dart';
import '../widgets/own_report_card.dart';

import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../app/navigation.dart';

class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen(this.c, {super.key});
  final LaqeitahaController c;
  @override
  Widget build(BuildContext context) => RefreshIndicator(
    onRefresh: c.refresh,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      children: [
        const Text(
          'كل بلاغ، وراه حكاية.',
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Text('تابع بلاغاتك وراجع طلبات الاستلام.'),
        if (c.draft != null)
          Padding(
            padding: const EdgeInsets.only(top: 18),
            child: SoftCard(
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.edit_note),
                title: const Text('عندك بلاغ لسه مكمّلتوش'),
                subtitle: const Text('مسودة محفوظة على الجهاز'),
                trailing: const Icon(Icons.arrow_forward),
                onTap: () => composeReport(context, c),
              ),
            ),
          ),
        if (c.mine.isEmpty)
          EmptyBoard(
            title: 'مفيش بلاغات باسمك لسه',
            body: 'بلّغ عن حاجة ضاعت منك أو حاجة لقيتها في الجامعة.',
            action: () => composeReport(context, c),
            label: 'أضف بلاغ',
          ),
        for (final r in c.mine) OwnReportCard(c, r),
        const SectionTitle('طلبات الاستلام اللي أرسلتها'),
        if (!c.claims.any((cl) => cl.claimantId == c.userId))
          const Text('لما تلاقي غرضك، افتح البلاغ وابعث دليل ملكيتك.'),
        for (final claim in c.claims.where((cl) => cl.claimantId == c.userId))
          SubmittedClaimCard(c, claim),
      ],
    ),
  );
}
