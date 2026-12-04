import 'package:laqeitaha/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../app/navigation.dart';

class UpdatesScreen extends StatefulWidget {
  const UpdatesScreen(this.c, {super.key});
  final LaqeitahaController c;
  @override
  State<UpdatesScreen> createState() => _UpdatesState();
}

class _UpdatesState extends State<UpdatesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.c.readNotifications();
    });
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.c,
    builder: (context, _) {
      final c = widget.c;
      return Scaffold(
        appBar: AppBar(title: const Text('إيه الجديد؟')),
        body: RefreshIndicator(
          onRefresh: c.refresh,
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: 1 + c.matches.length + c.claims.length,
            physics: const AlwaysScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  children: [
                    const Text(
                      'تنبيهات داخل التطبيق؛ بتتحدث عند فتحه أو تحديث الصفحة.',
                      style: TextStyle(fontSize: 12, height: 1.8),
                    ),
                    if (c.matches.isEmpty && c.claims.isEmpty)
                      const EmptyBoard(
                        title: 'كل حاجة هادية',
                        body: 'هتلاقي هنا التطابقات الجديدة وتحديثات طلبات الاستلام.',
                        icon: Icons.notifications_none,
                      ),
                  ],
                );
              }
              final row = index - 1;
              if (row < c.matches.length) {
                final match = c.matches[row];
                return ListTile(
                  leading: const Icon(Icons.auto_awesome_outlined),
                  title: Text(c.report(match.targetId)?.title ?? 'تطابق محتمل'),
                  subtitle: const Text('بلاغ قريب من مواصفات غرضك'),
                  onTap: () => openReport(context, c, match.targetId),
                );
              }
              final claim = c.claims[row - c.matches.length];
              return ListTile(
                leading: const Icon(Icons.mark_email_unread_outlined),
                title: Text(c.report(claim.reportId)?.title ?? 'طلب استلام'),
                subtitle: Text(claim.statusLabel),
                onTap: () => openReport(context, c, claim.reportId),
              );
            },
          ),
        ),
      );
    },
  );
}
