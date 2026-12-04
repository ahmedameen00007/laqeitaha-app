import 'package:laqeitaha/widgets/common.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/genia_models.dart';
import '../providers/genia_providers.dart';
import '../models/app_failure.dart';

class GeniaSettingsScreen extends ConsumerStatefulWidget {
  const GeniaSettingsScreen({super.key});
  @override
  ConsumerState<GeniaSettingsScreen> createState() =>
      _GeniaSettingsScreenState();
}

class _GeniaSettingsScreenState extends ConsumerState<GeniaSettingsScreen> {
  final _form = GlobalKey<FormState>();
  final _keys = List.generate(3, (_) => TextEditingController());
  final _projects = List.generate(3, (_) => TextEditingController());
  bool _loaded = false, _saving = false;
  String? _message;

  @override
  void dispose() {
    for (final c in [..._keys, ..._projects]) {
      c.dispose();
    }
    super.dispose();
  }

  void _load(GeniaSettings settings) {
    if (_loaded) return;
    _loaded = true;
    for (var i = 0; i < settings.credentials.length && i < 3; i++) {
      _keys[i].text = settings.credentials[i].key;
      _projects[i].text = settings.credentials[i].project;
    }
  }

  Future<void> _save({bool clear = false}) async {
    if (!clear && !_form.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      final settings = clear
          ? const GeniaSettings()
          : GeniaSettings(
              model: defaultGeniaModel,
              credentials: [
                for (var i = 0; i < 3; i++)
                  if (_keys[i].text.trim().isNotEmpty)
                    GeniaCredential(
                      key: _keys[i].text.trim(),
                      project: _projects[i].text.trim(),
                    ),
              ],
            );
      await ref.read(geniaSettingsProvider.notifier).save(settings);
      if (!mounted) return;
      if (clear) {
        for (final c in [..._keys, ..._projects]) {
          c.clear();
        }
      }
      setState(
        () => _message = clear
            ? 'اتمسحت المفاتيح من الجهاز.'
            : 'اتحفظ الإعداد. افتح البحث الذكي واكتب وصف الغرض.',
      );
    } catch (e) {
      if (mounted) {
        setState(
          () =>
              _message = e is AppFailure ? e.message : 'تعذر حفظ إعداد Genia.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(geniaSettingsProvider);
    if (settings.hasValue) _load(settings.requireValue);
    return Scaffold(
      appBar: AppBar(title: const Text('إعداد Genia')),
      body: settings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(geniaSettingsProvider),
            child: const Text('تعذر تحميل الإعداد — إعادة المحاولة'),
          ),
        ),
        data: (_) => Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: Form(
              key: _form,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  ..._introduction(),

                  for (var i = 0; i < 3; i++) _credentialFields(i),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _saving ? null : () => _save(),
                    child: const Text('احفظ إعداد Genia'),
                  ),
                  TextButton(
                    onPressed: _saving ? null : () => _save(clear: true),
                    child: const Text('امسح المفاتيح من الجهاز'),
                  ),
                  if (_saving) const LinearProgressIndicator(),
                  if (_message != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(_message!),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _introduction() => [
    const Text(
      'بحث بالوصف، من غير لابتوب.',
      style: TextStyle(fontSize: 25, fontWeight: FontWeight.w700),
    ),
    const SizedBox(height: 12),
    const Text(
      'اتصال مباشر من جهازك إلى Google بالإنترنت. أضف مفتاحك الشخصي من AI Studio. المفاتيح محفوظة في المخزن الآمن على الجهاز، وليست مضمّنة في APK.',
      style: TextStyle(height: 1.8),
    ),
    ListTile(
      contentPadding: EdgeInsets.zero,
      title: const SelectableText(
        'aistudio.google.com/apikey',
        textDirection: TextDirection.ltr,
      ),
      trailing: IconButton(
        tooltip: 'انسخ رابط AI Studio',
        icon: const Icon(Icons.copy),
        onPressed: () => Clipboard.setData(
          const ClipboardData(text: 'https://aistudio.google.com/apikey'),
        ),
      ),
    ),
    const SoftCard(
      child: Text(
        'مفتاح واحد يكفي. الخانتان الأخريان اختياريتان. Google تحسب الحصة على المشروع؛ مفاتيح نفس المشروع تشترك في الحصة. عند 429 نتوقف عن استخدام المشروع خلال مهلة الانتظار ونجرّب إعدادًا آخر متاحًا، بحد أقصى 3 محاولات.',
        style: TextStyle(fontSize: 12, height: 1.8),
      ),
    ),
    const SizedBox(height: 20),
  ];

  Widget _credentialFields(int i) => Padding(
    padding: const EdgeInsets.only(top: 18),
    child: SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'المفتاح ${i + 1}${i == 0 ? '' : ' — اختياري'}',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _keys[i],
            obscureText: true,
            enableSuggestions: false,
            autocorrect: false,
            keyboardType: TextInputType.visiblePassword,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(labelText: 'Genia API key'),
            validator: (v) => i == 0 && (v?.trim().isEmpty ?? true)
                ? 'أضف المفتاح الأول'
                : (v?.trim().isNotEmpty ?? false) && v!.trim().length < 10
                ? 'راجع المفتاح'
                : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _projects[i],
            textDirection: TextDirection.ltr,
            maxLength: 100,
            decoration: const InputDecoration(
              labelText: 'Google Project ID',
              hintText: 'my-campus-project',
            ),
            validator: (v) => _keys[i].text.trim().isEmpty
                ? null
                : RegExp(r'^[a-zA-Z0-9._-]{1,100}$').hasMatch(v?.trim() ?? '')
                ? null
                : 'اكتب معرّف المشروع من AI Studio',
          ),
        ],
      ),
    ),
  );
}
