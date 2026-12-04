import 'package:laqeitaha/widgets/common.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../theme/app_theme.dart';
import '../models/board_models.dart';

/// A schematic directory until a university supplies actual map data.
class CampusPlacesScreen extends StatelessWidget {
  const CampusPlacesScreen(this.c, {super.key});
  final LaqeitahaController c;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('دليل أماكن الجامعة')),
    body: SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'آخر مرة كانت فين؟',
            style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          const Text(
            'اختار مكانًا لمشاهدة بلاغاته. الرسم توضيحي، ولا يمثل مواقع المباني الفعلية أو موقعك الحالي.',
            style: TextStyle(height: 1.8, fontSize: 13),
          ),
          const SizedBox(height: 20),
          SoftCard(
            color: Theme.of(context).colorScheme.primaryContainer
                .withValues(alpha: .35),
            padding: const EdgeInsets.all(14),
            child: LayoutBuilder(
              builder: (context, constraints) => SizedBox(
                height: 310,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _CampusPathPainter(
                          Theme.of(context).colorScheme.primary
                              .withValues(alpha: .22),
                        ),
                      ),
                    ),
                    for (var i = 0; i < 6; i++)
                      Positioned(
                        left: (i % 3) * (constraints.maxWidth / 3),
                        top: i < 3 ? 15 : 180,
                        width: constraints.maxWidth / 3,
                        child: Column(
                          children: [
                            Tooltip(
                              message: campusPlaces[i + 1],
                              child: IconButton.filledTonal(
                                onPressed: () =>
                                    context.pop(campusPlaces[i + 1]),
                                style: IconButton.styleFrom(
                                  minimumSize: const Size(58, 58),
                                  backgroundColor: Theme.of(context)
                                      .colorScheme
                                      .surface,
                                ),
                                icon: Badge(
                                  label: Text(
                                    '${c.reports.where((r) => r.open && r.place == campusPlaces[i + 1]).length}',
                                  ),
                                  child: Icon(
                                    [
                                      Icons.local_library_outlined,
                                      Icons.engineering_outlined,
                                      Icons.business_outlined,
                                      Icons.restaurant_outlined,
                                      Icons.school_outlined,
                                      Icons.sports_soccer_outlined,
                                    ][i],
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              campusPlaces[i + 1],
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    const Align(
                      alignment: Alignment.center,
                      child: Text(
                        'مساحة الجامعة',
                        style: TextStyle(fontSize: 12, color: petrol),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SectionTitle('البلاغات حسب المكان'),
          for (final place in campusPlaces.skip(1))
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: SoftCard(
                padding: EdgeInsets.zero,
                child: ListTile(
                  leading: const Icon(Icons.place_outlined),
                  title: Text(place),
                  subtitle: Text(
                    '${c.reports.where((r) => r.open && r.place == place).length} بلاغ نشط',
                  ),
                  trailing: const Icon(Icons.chevron_left),
                  onTap: () => context.pop(place),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}

class _CampusPathPainter extends CustomPainter {
  const _CampusPathPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 16
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width / 6, 50)
      ..lineTo(size.width / 6, 145)
      ..lineTo(size.width * 5 / 6, 145)
      ..lineTo(size.width * 5 / 6, 220);
    canvas.drawPath(path, paint);
    for (final x in [size.width / 6, size.width / 2, size.width * 5 / 6]) {
      canvas.drawLine(Offset(x, 50), Offset(x, 220), paint);
    }
  }

  @override
  bool shouldRepaint(_CampusPathPainter oldDelegate) =>
      oldDelegate.color != color;
}
