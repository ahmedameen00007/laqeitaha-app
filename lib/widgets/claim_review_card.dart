import 'package:laqeitaha/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../models/board_models.dart';

class ClaimReviewCard extends StatelessWidget {
  const ClaimReviewCard(this.c, this.claim, {super.key});
  final LaqeitahaController c;
  final OwnershipClaim claim;
  @override
  Widget build(BuildContext context) => SoftCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.person_outline),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                claim.claimantName,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        StatusPill(claim.statusLabel, found: claim.status != 'rejected'),
        const SizedBox(height: 12),
        SelectableText(claim.answer, style: const TextStyle(height: 1.8)),
        const SizedBox(height: 10),
        SelectableText(claim.contact),
        if (claim.message.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(claim.message),
          ),
        if (claim.status == 'pending' &&
            c.report(claim.reportId)?.open == true) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            children: [
              FilledButton(
                onPressed: c.busy ? null : () => _review(context, true),
                child: const Text('قبول وتنسيق التسليم'),
              ),
              TextButton(
                onPressed: c.busy ? null : () => _review(context, false),
                child: const Text('رفض الطلب'),
              ),
            ],
          ),
        ],
      ],
    ),
  );
  Future<void> _review(BuildContext context, bool approve) async {
    final message = TextEditingController();
    final form = GlobalKey<FormState>();
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(approve ? 'اتفقوا على التسليم' : 'رفض الطلب'),
        content: Form(
          key: form,
          child: TextFormField(
            controller: message,
            maxLength: 500,
            maxLines: 4,
            decoration: InputDecoration(
              labelText: approve
                  ? 'مكان عام وموعد / وسيلة تنسيق'
                  : 'رسالة توضيح — اختياري',
            ),
            validator: (v) => approve && (v == null || v.trim().length < 8)
                ? 'اكتب تفاصيل التنسيق'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              if (form.currentState!.validate()) Navigator.pop(context, true);
            },
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
    if (yes == true) await c.review(claim, approve, message.text);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    message.dispose();
  }
}
