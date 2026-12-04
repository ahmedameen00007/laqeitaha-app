import 'package:laqeitaha/widgets/common.dart';

import '../widgets/claim_review_card.dart';

import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../theme/app_theme.dart';
import '../models/board_models.dart';

class ReportDetail extends StatefulWidget {
  const ReportDetail(this.c, this.id, {super.key});
  final LaqeitahaController c;
  final String id;
  @override
  State<ReportDetail> createState() => _ReportDetailState();
}

class _ReportDetailState extends State<ReportDetail> {
  Future<String>? _secret;
  @override
  void initState() {
    super.initState();
    if (widget.c.report(widget.id)?.ownerId == widget.c.userId) {
      _secret = widget.c.privateDetail(widget.id);
    }
  }

  Future<void> _close(String status) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          status == 'returned' ? 'الغرض رجع لصاحبه؟' : 'إغلاق البلاغ؟',
        ),
        content: Text(
          status == 'returned'
              ? 'أكد التسليم الفعلي فقط. البلاغ هيخرج من البحث والتطابقات.'
              : 'البلاغ مش هيظهر في البلاغات النشطة، وطلبات الاستلام هتتقفل.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    if (yes == true) await widget.c.closeReport(widget.id, status);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.c,
    builder: (context, _) {
      final c = widget.c, item = widget.c.report(widget.id);
      if (item == null) {
        return Scaffold(
          appBar: AppBar(title: const Text('البلاغ')),
          body: const EmptyBoard(
            title: 'البلاغ غير متاح',
            body: 'يمكن يكون اتقفل أو اتحذف. ارجع وحدّث الصفحة.',
          ),
        );
      }
      final mine = item.ownerId == c.userId;
      final ownClaim = c.claims
          .where((cl) => cl.reportId == item.id && cl.claimantId == c.userId)
          .firstOrNull;
      return Scaffold(
        appBar: AppBar(
          title: const Text('تفاصيل البلاغ'),
          actions: [
            IconButton(
              tooltip: 'حفظ البلاغ',
              onPressed: c.busy ? null : () => c.bookmark(item.id),
              icon: Icon(
                c.bookmarks.contains(item.id)
                    ? Icons.bookmark
                    : Icons.bookmark_border,
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ..._summary(context, c, item),
                  const SectionTitle('تفاصيل تهمّك'),
                  SelectableText(
                    item.description,
                    style: const TextStyle(fontSize: 16, height: 1.9),
                  ),
                  ..._publicVerification(context, c, item),
                  ..._privateVerification(context, c, item, mine),
                  if (mine) ...[
                    ..._ownerActions(context, c, item),
                  ] else if (ownClaim != null) ...[
                    ..._existingClaim(context, item, ownClaim),
                  ] else if (item.open && item.kind == ReportKind.found) ...[
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: c.busy ? null : () => _claim(item),
                      icon: const Icon(Icons.front_hand_outlined),
                      label: Text(
                        item.isSample
                            ? 'جرّب طلب الاستلام'
                            : 'أعتقد إنها حاجتي',
                      ),
                    ),
                  ] else if (item.open) ...[
                    const SizedBox(height: 20),
                    const SoftCard(
                      child: Text(
                        'لقيت غرض بالمواصفات دي؟ انشر بلاغ «لقيت حاجة» من الرئيسية عشان يظهر كتطابق محتمل لصاحب المفقود.',
                        style: TextStyle(height: 1.8),
                      ),
                    ),
                  ],
                  ..._notices(context, c, item),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
  Widget _meta(IconData icon, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 17),
      const SizedBox(width: 7),
      Flexible(child: Text(label, style: const TextStyle(fontSize: 12))),
    ],
  );
  Future<void> _claim(ItemReport item) =>
      context.push<void>('/reports/${item.id}/claim');
  List<Widget> _summary(
    BuildContext context,
    LaqeitahaController c,
    ItemReport item,
  ) => [
    ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ItemArt(item, height: 245),
    ),
    const SizedBox(height: 22),
    Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        StatusPill(item.kindLabel, found: item.kind == ReportKind.found),
        StatusPill(item.statusLabel),
        if (item.isSample) const StatusPill('بلاغ تجريبي', found: false),
      ],
    ),
    const SizedBox(height: 14),
    SelectableText(
      item.title,
      style: const TextStyle(
        fontSize: 27,
        height: 1.5,
        fontWeight: FontWeight.w700,
      ),
    ),
    const SizedBox(height: 14),
    SoftCard(
      child: Wrap(
        spacing: 20,
        runSpacing: 12,
        children: [
          _meta(Icons.location_on_outlined, item.place),
          _meta(Icons.calendar_today_outlined, shortDate(item.eventDate)),
          _meta(categoryIcon(item.category), categoryNames[item.category]!),
          if (item.color.isNotEmpty) _meta(Icons.palette_outlined, item.color),
        ],
      ),
    ),
  ];

  List<Widget> _publicVerification(
    BuildContext context,
    LaqeitahaController c,
    ItemReport item,
  ) => [
    if (item.kind == ReportKind.found) ...[
      const SectionTitle('قبل الاستلام'),
      SoftCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(Icons.verified_user_outlined, color: petrol),
                SizedBox(width: 10),
                Text(
                  'إثبات الملكية',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(item.question, style: const TextStyle(height: 1.8)),
            const SizedBox(height: 8),
            const Text(
              'إجابتك ووسيلة تواصلك يوصلوا لصاحب البلاغ فقط، ولا يظهروا للعامة.',
              style: TextStyle(fontSize: 12, height: 1.8),
            ),
          ],
        ),
      ),
    ],
  ];

  List<Widget> _privateVerification(
    BuildContext context,
    LaqeitahaController c,
    ItemReport item,
    bool mine,
  ) => [
    if (mine && item.kind == ReportKind.found && _secret != null) ...[
      const SectionTitle('علامتك السرية'),
      FutureBuilder<String>(
        future: _secret,
        builder: (context, snapshot) => SoftCard(
          child: snapshot.hasError
              ? Column(
                  children: [
                    const Text('تعذر تحميل العلامة السرية.'),
                    TextButton(
                      onPressed: () =>
                          setState(() => _secret = c.privateDetail(item.id)),
                      child: const Text('إعادة المحاولة'),
                    ),
                  ],
                )
              : snapshot.hasData
              ? SelectableText(
                  snapshot.data!,
                  style: const TextStyle(height: 1.8),
                )
              : const LinearProgressIndicator(),
        ),
      ),
    ],
  ];

  List<Widget> _ownerActions(
    BuildContext context,
    LaqeitahaController c,
    ItemReport item,
  ) => [
    const SectionTitle('طلبات الاستلام'),
    if (!c.claims.any((cl) => cl.reportId == item.id))
      const SoftCard(
        child: Text('لسه مفيش طلبات. لو الغرض رجع لصاحبه، حدّث حالة البلاغ.'),
      ),
    for (final claim in c.claims.where((cl) => cl.reportId == item.id))
      Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: ClaimReviewCard(c, claim),
      ),
    if (item.open || item.status == 'reserved') ...[
      const SizedBox(height: 20),
      FilledButton.icon(
        onPressed: c.busy ? null : () => _close('returned'),
        icon: const Icon(Icons.handshake_outlined),
        label: const Text('تم التسليم / لقيت غرضي'),
      ),
      TextButton(
        onPressed: c.busy ? null : () => _close('closed'),
        child: const Text('إغلاق البلاغ'),
      ),
    ],
  ];
  List<Widget> _existingClaim(
    BuildContext context,
    ItemReport item,
    OwnershipClaim ownClaim,
  ) => [
    const SectionTitle('طلبك'),
    SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          StatusPill(
            ownClaim.statusLabel,
            found: ownClaim.status != 'rejected',
          ),
          if (ownClaim.message.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SelectableText(ownClaim.message),
            ),
          const SizedBox(height: 10),
          const Text(
            'التسليم يكون في مكان عام داخل الجامعة، بعد التحقق من التفاصيل.',
            style: TextStyle(fontSize: 12, height: 1.8),
          ),
        ],
      ),
    ),
    if (ownClaim.status == 'rejected' && item.open)
      TextButton(
        onPressed: () => _claim(item),
        child: const Text('أرسل طلبًا جديدًا بتفاصيل أوضح'),
      ),
  ];

  List<Widget> _notices(
    BuildContext context,
    LaqeitahaController c,
    ItemReport item,
  ) => [
    if (item.isSample)
      const Padding(
        padding: EdgeInsets.only(top: 16),
        child: Text(
          'ده بلاغ تجريبي؛ مفيش صاحب حقيقي هيرد على الطلب.',
          style: TextStyle(fontSize: 12, height: 1.8),
        ),
      ),
    if (c.error != null)
      Padding(
        padding: const EdgeInsets.only(top: 16),
        child: Text(
          c.error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
  ];
}
