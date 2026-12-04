import 'dart:convert';

import 'package:material_ui/material_ui.dart';

import '../models/board_models.dart';
import '../theme/app_theme.dart';

IconData categoryIcon(ItemCategory category) => switch (category) {
  ItemCategory.electronics => Icons.headphones_rounded,
  ItemCategory.bags => Icons.backpack_rounded,
  ItemCategory.cards => Icons.badge_rounded,
  ItemCategory.keys => Icons.key_rounded,
  ItemCategory.books => Icons.menu_book_rounded,
  ItemCategory.clothing => Icons.checkroom_rounded,
  ItemCategory.other => Icons.inventory_2_rounded,
};

class Brand extends StatelessWidget {
  const Brand({super.key, this.large = false});
  final bool large;
  @override
  Widget build(BuildContext context) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: AlignmentDirectional.centerStart,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: large ? 62 : 40,
          height: large ? 62 : 40,
          decoration: BoxDecoration(
            color: petrol,
            borderRadius: BorderRadius.circular(large ? 22 : 14),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset('assets/icons/laqeitaha.png', fit: BoxFit.cover),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'لقّيتها',
              style: TextStyle(
                fontSize: large ? 34 : 25,
                fontWeight: FontWeight.w700,
                height: 1.25,
              ),
            ),
            if (large)
              Text(
                'الحاجة ترجع لأصحابها',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 13,
                ),
              ),
          ],
        ),
      ],
    ),
  );
}

class SoftCard extends StatelessWidget {
  const SoftCard({
    super.key,
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  @override
  Widget build(BuildContext context) => Material(
    color: color ?? Theme.of(context).colorScheme.surface,
    clipBehavior: Clip.antiAlias,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: BorderSide(
        color: Theme.of(context).colorScheme.outlineVariant
            .withValues(alpha: .5),
      ),
    ),
    child: Padding(padding: padding, child: child),
  );
}

class StatusPill extends StatelessWidget {
  const StatusPill(this.text, {super.key, this.found = true});
  final String text;
  final bool found;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(
      color: found ? const Color(0xFFDFF3E7) : const Color(0xFFFFE8DA),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: found ? const Color(0xFF235C43) : const Color(0xFF9A421E),
      ),
    ),
  );
}

class ItemArt extends StatelessWidget {
  const ItemArt(this.item, {super.key, this.height = 140});
  final ItemReport item;
  final double height;
  @override
  Widget build(BuildContext context) {
    if (item.photo != null) {
      try {
        return Image.memory(
          base64Decode(item.photo!),
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          cacheWidth: 700,
          errorBuilder: (_, _, _) => _placeholder(),
        );
      } on FormatException {
        return _placeholder();
      }
    }
    return _placeholder();
  }

  Widget _placeholder() {
    final backgrounds = [
      const Color(0xFFE0EAE6),
      const Color(0xFFEDE4D8),
      const Color(0xFFE6E5F1),
      const Color(0xFFFAE8C9),
    ];
    final bg = backgrounds[item.category.index % backgrounds.length];
    return Container(
      height: height,
      width: double.infinity,
      color: bg,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            right: -22,
            top: -35,
            child: Container(
              width: 135,
              height: 135,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: .55),
                  width: 22,
                ),
              ),
            ),
          ),
          Transform.rotate(
            angle: -.14,
            child: Icon(
              categoryIcon(item.category),
              size: height * .53,
              color: const Color(0xFF375D59),
            ),
          ),
          Positioned(
            bottom: 8,
            left: 10,
            child: Text(
              'رسم توضيحي',
              style: TextStyle(fontSize: 9, color: ink.withValues(alpha: .65)),
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyBoard extends StatelessWidget {
  const EmptyBoard({
    super.key,
    required this.title,
    required this.body,
    this.action,
    this.label,
    this.icon = Icons.search_off_rounded,
  });
  final String title, body;
  final VoidCallback? action;
  final String? label;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 38,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          body,
          textAlign: TextAlign.center,
          style: TextStyle(
            height: 1.7,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        if (action != null) ...[
          const SizedBox(height: 20),
          FilledButton(onPressed: action, child: Text(label ?? 'ابدأ')),
        ],
      ],
    ),
  );
}

String shortDate(DateTime date) {
  final local = date.toLocal();
  return '${local.day}/${local.month}/${local.year}';
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 14),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w700),
          ),
        ),
        ?trailing,
      ],
    ),
  );
}
