import 'package:laqeitaha/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../models/board_models.dart';
import '../app/navigation.dart';

class SubmittedClaimCard extends StatelessWidget {
  const SubmittedClaimCard(this.c, this.claim, {super.key});
  final LaqeitahaController c;
  final OwnershipClaim claim;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            c.report(claim.reportId)?.title ?? 'بلاغ مغلق',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          StatusPill(claim.statusLabel, found: claim.status != 'rejected'),
          if (claim.message.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: SelectableText(claim.message),
            ),
          TextButton(
            onPressed: () => openReport(context, c, claim.reportId),
            child: const Text('افتح البلاغ'),
          ),
        ],
      ),
    ),
  );
}
