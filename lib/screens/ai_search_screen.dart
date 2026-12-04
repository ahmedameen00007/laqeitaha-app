import 'package:laqeitaha/widgets/common.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/genia_models.dart';
import '../providers/app_providers.dart';
import '../providers/genia_providers.dart';
import '../widgets/report_card.dart';

class AiSearchScreen extends ConsumerStatefulWidget {
  const AiSearchScreen({super.key});
  @override
  ConsumerState<AiSearchScreen> createState() => _AiSearchScreenState();
}

class _AiSearchScreenState extends ConsumerState<AiSearchScreen> {
  final _form = GlobalKey<FormState>();
  final _description = TextEditingController();
  bool _consent = false;
  @override
  void initState() {
    super.initState();
    _description.text = ref.read(geniaSearchProvider).value?.query ?? '';
  }

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  void _search() {
    if (!_form.currentState!.validate() || !_consent) return;
    FocusScope.of(context).unfocus();
    ref.read(geniaSearchProvider.notifier).search(_description.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final result = ref.watch(geniaSearchProvider);
    final settings = ref.watch(geniaSettingsProvider);
    final board = ref.watch(boardControllerProvider);
    final data = result.value;
    final hits =
        data?.hits.where((h) => h.resolve(board.reports) != null).toList() ??
        <GeniaHit>[];
    return Scaffold(
      appBar: AppBar(
        title: const Text('اوصفها لـGenia'),
        actions: [
          IconButton(
            tooltip: 'إعداد Genia',
            onPressed: () => context.push('/genia-settings'),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 650),
          child: ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: 1 + hits.length,
            itemBuilder: (context, index) {
              if (index == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ..._searchForm(
                      settings.value?.configured == true,
                      result.isLoading,
                    ),
                    ..._status(result, hits.isEmpty),
                  ],
                );
              }
              final hit = hits[index - 1];
              return Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Column(
                  children: [
                    SizedBox(
                      height: MediaQuery.textScalerOf(context).scale(1) > 1.3
                          ? 350
                          : 300,
                      child: ReportCard(board, hit.resolve(board.reports)!),
                    ),
                    Wrap(
                      spacing: 6,
                      children: [
                        for (final reason in hit.reasons)
                          Chip(label: Text(reason)),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _searchForm(bool configured, bool loading) => [
    const Text(
      'فاكر شكلها؟ احكي لنا.',
      style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700),
    ),
    const SizedBox(height: 8),
    const Text(
      'Genia يقارن وصفك ببلاغات الطلاب ويعرض الأقرب. مش محتاج تنشر بلاغ الأول. البحث يشمل المفقودات والموجودات النشطة من الحسابات الأخرى.',
      style: TextStyle(height: 1.8),
    ),
    const SizedBox(height: 16),
    Form(
      key: _form,
      child: TextFormField(
        controller: _description,
        maxLines: 4,
        maxLength: 1500,
        decoration: const InputDecoration(
          labelText: 'وصف الحاجة اللي بتدور عليها',
          hintText:
              'مثلًا: سماعات لاسلكية بيضاء في علبة صغيرة، ضاعت عند المكتبة',
          alignLabelWithHint: true,
        ),
        validator: (v) => v == null || v.trim().length < 8
            ? 'اكتب وصفًا من 8 أحرف على الأقل'
            : null,
      ),
    ),
    CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      value: _consent,
      onChanged: loading ? null : (v) => setState(() => _consent = v ?? false),
      title: const Text(
        'أوافق على إرسال الوصف ومواصفات البلاغات العامة إلى Google.',
        style: TextStyle(fontSize: 12),
      ),
      subtitle: const Text(
        'بدون علامات الملكية أو التواصل. استخدم وصفًا عامًا؛ بيانات الخدمة المجانية قد تُستخدم لتحسين منتجات Google.',
        style: TextStyle(fontSize: 11),
      ),
    ),
    if (!configured)
      OutlinedButton.icon(
        onPressed: () => context.push('/genia-settings'),
        icon: const Icon(Icons.key_outlined),
        label: const Text('أضف مفتاح Genia لتفعيل البحث'),
      ),
    FilledButton.icon(
      onPressed: loading || !configured || !_consent ? null : _search,
      icon: const Icon(Icons.auto_awesome),
      label: Text(loading ? 'Genia بيدوّر…' : 'دور على الحاجة بالـAI'),
    ),
    const SizedBox(height: 16),
  ];

  List<Widget> _status(AsyncValue<GeniaSearchResult?> result, bool empty) => [
    if (result.isLoading) const LinearProgressIndicator(),
    if (result.hasError)
      SoftCard(
        child: Column(
          children: [
            Text(result.error.toString()),
            TextButton(onPressed: _search, child: const Text('إعادة المحاولة')),
          ],
        ),
      ),
    if (!result.isLoading && !result.hasError && result.value != null) ...[
      Text(
        'نتائج الوصف: «${result.value!.query}»',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      Text(
        'تمت مراجعة ${result.value!.scanned} بلاغًا. اقتراحات Genia لا تثبت الملكية.',
        style: const TextStyle(fontSize: 12, height: 1.8),
      ),
      if (result.value!.keySlot >= 0)
        Text(
          'اتصال Google نجح عبر المفتاح ${result.value!.keySlot + 1}.',
          style: const TextStyle(fontSize: 11),
        ),
      if (empty)
        const EmptyBoard(
          title: 'مفيش بلاغ مناسب حاليًا',
          body: 'غيّر الوصف أو جرّب بعد إضافة بلاغات من حساب آخر.',
        ),
    ],
  ];
}
