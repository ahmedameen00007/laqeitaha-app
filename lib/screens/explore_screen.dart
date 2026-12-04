import 'package:laqeitaha/widgets/common.dart';
import 'package:laqeitaha/services/text_matching.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../providers/board_controller.dart';
import '../theme/app_theme.dart';
import '../models/board_models.dart';
import '../app/navigation.dart';
import '../widgets/report_grid.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen(this.c, {super.key});
  final LaqeitahaController c;
  @override
  State<ExploreScreen> createState() => _ExploreState();
}

class _ExploreState extends State<ExploreScreen> {
  String _query = '', _place = 'كل الجامعة';
  ReportKind? _kind;
  ItemCategory? _category;
  bool _saved = false;
  int _visible = 12, _filteredCount = 0;
  final _scroll = ScrollController();
  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 350 && _visible < _filteredCount) {
        setState(() => _visible += 12);
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.c;
    final tokens = itemTokens(_query);
    final items = c.reports
        .where(
          (r) =>
              r.open &&
              (_kind == null || r.kind == _kind) &&
              (_category == null || r.category == _category) &&
              (_place == 'كل الجامعة' || r.place == _place) &&
              (!_saved || c.bookmarks.contains(r.id)) &&
              tokens.every(
                itemTokens('${r.title} ${r.description} ${r.color} ${r.place}')
                    .contains,
              ),
        )
        .toList();
    _filteredCount = items.length;
    return RefreshIndicator(
      onRefresh: c.refresh,
      child: CustomScrollView(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            sliver: SliverList.list(
              children: [
                _greeting(context, c),
                const SizedBox(height: 17),
                _hero(context, c),
                const SizedBox(height: 12),
                FilledButton.tonalIcon(
                  onPressed: () => context.push('/ai-search'),
                  icon: const Icon(Icons.auto_awesome),
                  label: const Text('اوصفها لـGenia — دور بالـAI'),
                ),
                const SizedBox(height: 20),
                _search(context),
                if (_place != 'كل الجامعة')
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: InputChip(
                      label: Text(_place),
                      onDeleted: () => setState(() => _place = 'كل الجامعة'),
                    ),
                  ),
                const SizedBox(height: 14),
                _kindFilters(context),
                const SizedBox(height: 8),
                _categoryFilters(context),
                SectionTitle(
                  'آخر البلاغات',
                  trailing: Text(
                    '${items.length} بلاغ',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (items.isEmpty)
            SliverToBoxAdapter(
              child: EmptyBoard(
                title: c.reports.isEmpty
                    ? 'لسه أول الحكاية'
                    : 'مفيش نتائج بالمواصفات دي',
                body: c.reports.isEmpty
                    ? 'أضف أول بلاغ، أو افتح بيانات العرض من حسابي لتجربة الفكرة.'
                    : 'جرّب وصف أقصر أو غيّر المكان والتصنيف.',
                action: c.reports.isEmpty
                    ? () => composeReport(context, c)
                    : null,
                label: 'أضف أول بلاغ',
              ),
            ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: ReportGrid(c, items.take(_visible).toList()),
            ),
          ),
          if (items.length > _visible)
            SliverToBoxAdapter(
              child: TextButton(
                onPressed: () => setState(() => _visible += 12),
                child: const Text('عرض المزيد من البلاغات'),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context, LaqeitahaController c) => Container(
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: petrol,
      borderRadius: BorderRadius.circular(26),
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'حاجتك هترجع.\nوالخير هيلفّ.',
                style: TextStyle(
                  color: heroForeground,
                  fontSize: 27,
                  height: 1.45,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'دور على اللي ضاع، أو بلّغ عن اللي لقيته.',
                style: TextStyle(color: heroMuted, fontSize: 12, height: 1.7),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: () =>
                        composeReport(context, c, kind: ReportKind.lost),
                    style: FilledButton.styleFrom(
                      backgroundColor: heroAction,
                      foregroundColor: ink,
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('ضاع مني'),
                  ),
                  OutlinedButton(
                    onPressed: () =>
                        composeReport(context, c, kind: ReportKind.found),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: heroForeground,
                      side: const BorderSide(color: heroOutline),
                      minimumSize: const Size(0, 42),
                    ),
                    child: const Text('لقيت حاجة'),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        const ExcludeSemantics(
          child: Icon(Icons.saved_search_rounded, size: 64, color: heroAccent),
        ),
      ],
    ),
  );

  Widget _search(BuildContext context) => TextField(
    onChanged: (v) => setState(() => _query = v),
    decoration: InputDecoration(
      hintText: 'بتدور على إيه؟ سماعات، شنطة…',
      prefixIcon: const Icon(Icons.search_rounded),
      suffixIcon: IconButton(
        tooltip: 'فلترة بالمكان',
        onPressed: () async {
          final value = await showModalBottomSheet<String>(
            context: context,
            showDragHandle: true,
            isScrollControlled: true,
            builder: (context) => SafeArea(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'اختار المكان',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    for (final p in campusPlaces)
                      ListTile(
                        title: Text(p),
                        trailing: p == _place ? const Icon(Icons.check) : null,
                        onTap: () => Navigator.pop(context, p),
                      ),
                  ],
                ),
              ),
            ),
          );
          if (value != null && mounted) {
            setState(() => _place = value);
          }
        },
        icon: const Icon(Icons.tune_rounded),
      ),
    ),
  );

  Widget _kindFilters(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: 8,
      children: [
        ChoiceChip(
          label: const Text('الكل'),
          selected: _kind == null,
          onSelected: (_) => setState(() => _kind = null),
        ),
        ChoiceChip(
          label: const Text('مفقودات'),
          selected: _kind == ReportKind.lost,
          onSelected: (_) => setState(() => _kind = ReportKind.lost),
        ),
        ChoiceChip(
          label: const Text('موجودات'),
          selected: _kind == ReportKind.found,
          onSelected: (_) => setState(() => _kind = ReportKind.found),
        ),
        FilterChip(
          avatar: const Icon(Icons.bookmark_outline, size: 16),
          label: const Text('المحفوظات'),
          selected: _saved,
          onSelected: (v) => setState(() => _saved = v),
        ),
      ],
    ),
  );

  Widget _categoryFilters(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      spacing: 8,
      children: [
        for (final category in ItemCategory.values)
          FilterChip(
            label: Text(categoryNames[category]!),
            avatar: Icon(categoryIcon(category), size: 16),
            selected: _category == category,
            onSelected: (v) => setState(() => _category = v ? category : null),
          ),
      ],
    ),
  );

  Widget _greeting(BuildContext context, LaqeitahaController c) => Row(
    children: [
      IconButton(
        tooltip: 'دليل الأماكن',
        padding: EdgeInsets.zero,
        onPressed: () async {
          final place = await context.push<String>('/places');
          if (place != null && mounted) {
            setState(() => _place = place);
          }
        },
        icon: const Icon(Icons.map_outlined, size: 21),
      ),
      const SizedBox(width: 5),
      Expanded(
        child: Text(
          c.campus,
          style: TextStyle(
            fontSize: 12,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
      Text(
        'أهلًا ${c.name.split(' ').first}',
        style: const TextStyle(fontSize: 12),
      ),
    ],
  );
}
