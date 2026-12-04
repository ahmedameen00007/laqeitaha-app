import 'package:laqeitaha/widgets/common.dart';
import 'package:go_router/go_router.dart';

import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../models/board_models.dart';
import '../services/board_store.dart';
import '../models/app_failure.dart';

class ReportForm extends StatefulWidget {
  const ReportForm(this.c, {super.key, this.initialKind});
  final LaqeitahaController c;
  final ReportKind? initialKind;
  @override
  State<ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<ReportForm> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController(),
      _description = TextEditingController(),
      _color = TextEditingController();
  final _question = TextEditingController(), _private = TextEditingController();
  late String _id;
  ReportKind _kind = ReportKind.lost;
  ItemCategory _category = ItemCategory.other;
  String _place = campusPlaces[1];
  DateTime _date = DateTime.now();
  String? _photo;
  bool _allowPop = false, _submitting = false, _picking = false;
  @override
  void initState() {
    super.initState();
    _id = newItemId();
    _kind = widget.initialKind ?? ReportKind.lost;
    final draft = widget.initialKind == null ? widget.c.draft : null;
    if (draft != null) {
      _id = draft['id'] as String? ?? _id;
      _title.text = draft['title'] as String? ?? '';
      _description.text = draft['description'] as String? ?? '';
      _color.text = draft['color'] as String? ?? '';
      _question.text = draft['question'] as String? ?? '';
      _private.text = draft['private_detail'] as String? ?? '';
      _photo = draft['photo'] as String?;
      _kind = ReportKind.values.byName(draft['kind'] as String? ?? 'lost');
      _category = ItemCategory.values.byName(
        draft['category'] as String? ?? 'other',
      );
      _place = draft['place'] as String? ?? _place;
      _date = DateTime.tryParse(draft['event_date'] as String? ?? '') ?? _date;
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _color, _question, _private]) {
      c.dispose();
    }
    super.dispose();
  }

  Map<String, dynamic> _draft() => {
    'id': _id,
    'title': _title.text,
    'description': _description.text,
    'color': _color.text,
    'question': _question.text,
    'private_detail': _private.text,
    'photo': _photo,
    'kind': _kind.name,
    'category': _category.name,
    'place': _place,
    'event_date': _date.toIso8601String(),
  };
  Future<void> _leave() async {
    if (_submitting || _picking || widget.c.busy) return;

    if (_title.text.isEmpty && _description.text.isEmpty && _photo == null) {
      setState(() => _allowPop = true);
      context.pop();
      return;
    }
    final answer = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نحفظ البلاغ لوقت تاني؟'),
        content: const Text(
          'المسودة بتتحفظ على جهازك فقط. عندك مكان لمسودة واحدة.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, 'cancel'),
            child: const Text('أكمل كتابة'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, 'discard'),
            child: const Text('خروج بدون حفظ'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, 'save'),
            child: const Text('احفظ مسودة'),
          ),
        ],
      ),
    );
    if (!mounted || answer == null || answer == 'cancel') return;
    if (answer == 'save' && !await widget.c.saveDraft(_draft())) return;
    if (!mounted) return;
    setState(() => _allowPop = true);
    context.pop();
  }

  Future<void> _pickPhoto() async {
    if (_picking) return;
    setState(() => _picking = true);
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['jpg', 'jpeg', 'png', 'webp'],
      );
      if (files.isEmpty || !mounted) return;
      final file = files.first;
      if ((await file.length() ?? 0) > 3 * 1024 * 1024) {
        throw const AppFailure('اختار صورة أصغر من 3 ميجابايت.');
      }
      final bytes = await file.readAsBytes();
      if (bytes.length > 3 * 1024 * 1024) {
        throw const AppFailure('تعذر فتح الصورة أو حجمها أكبر من المسموح.');
      }
      if (mounted) setState(() => _photo = base64Encode(bytes));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e is AppFailure ? e.message : 'تعذر فتح الصورة.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _picking = false);
    }
  }

  Future<void> _publish() async {
    if (_submitting || widget.c.busy || !_form.currentState!.validate()) {
      return;
    }
    FocusScope.of(context).unfocus();
    setState(() => _submitting = true);
    final report = ItemReport(
      id: _id,
      ownerId: widget.c.userId,
      kind: _kind,
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category,
      place: _place,
      eventDate: _date,
      createdAt: DateTime.now(),
      color: _color.text.trim(),
      photo: _photo,
      question: _kind == ReportKind.found ? _question.text.trim() : '',
    );
    final success = await widget.c.publish(
      report,
      _kind == ReportKind.found ? _private.text.trim() : '',
    );
    if (!mounted) return;
    setState(() {
      _submitting = false;
      _allowPop = success;
    });
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('اتنشر البلاغ. يا رب ترجع لصاحبها 💚')),
      );
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.c,
    builder: (context, _) => PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) _leave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('بلاغ جديد'),
          leading: IconButton(
            tooltip: 'رجوع',
            onPressed: _leave,
            icon: const BackButtonIcon(),
          ),
          actions: [
            TextButton(
              onPressed: widget.c.busy || _submitting
                  ? null
                  : () async {
                      if (await widget.c.saveDraft(_draft()) &&
                          context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('المسودة اتحفظت على الجهاز'),
                          ),
                        );
                      }
                    },
              child: const Text('احفظ مسودة'),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    ..._introduction(context),
                    ..._photoSection(context),
                    const SizedBox(height: 20),
                    ..._descriptionSection(context),
                    const SizedBox(height: 12),
                    ..._locationSection(context),
                    ..._verificationSection(context),
                    ..._submitSection(context),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  List<Widget> _photoSection(BuildContext context) => [
    if (_photo == null)
      InkWell(
        onTap: _picking ? null : _pickPhoto,
        borderRadius: BorderRadius.circular(22),
        child: SoftCard(
          color: Theme.of(context).colorScheme.primaryContainer
              .withValues(alpha: .35),
          child: Column(
            children: [
              const Icon(Icons.add_photo_alternate_outlined, size: 38),
              const SizedBox(height: 8),
              Text(_picking ? 'جاري فتح الصورة…' : 'أضف صورة للغرض'),
              const SizedBox(height: 4),
              const Text(
                'اختياري · حتى 3 MB · اخفِ أي بيانات شخصية',
                style: TextStyle(fontSize: 11),
              ),
            ],
          ),
        ),
      )
    else
      Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.memory(
              base64Decode(_photo!),
              height: 190,
              width: double.infinity,
              fit: BoxFit.cover,
              cacheWidth: 800,
              errorBuilder: (_, _, _) =>
                  const Text('الصورة غير قابلة للعرض، اختار صورة أخرى'),
            ),
          ),
          TextButton.icon(
            onPressed: () => setState(() => _photo = null),
            icon: const Icon(Icons.delete_outline),
            label: const Text('إزالة الصورة'),
          ),
        ],
      ),
  ];

  List<Widget> _descriptionSection(BuildContext context) => [
    TextFormField(
      controller: _title,
      maxLength: 100,
      decoration: const InputDecoration(
        labelText: 'إيه الغرض؟',
        hintText: 'مثلًا: سماعات بيضاء بعلبتها',
      ),
      validator: (v) => v == null || v.trim().length < 3
          ? 'اكتب عنوانًا واضحًا من 3 أحرف على الأقل'
          : null,
    ),
    const SizedBox(height: 12),
    DropdownButtonFormField<ItemCategory>(
      initialValue: _category,
      key: ValueKey(_category),
      isExpanded: true,
      decoration: const InputDecoration(labelText: 'نوع الغرض'),
      items: [
        for (final cat in ItemCategory.values)
          DropdownMenuItem(value: cat, child: Text(categoryNames[cat]!)),
      ],
      onChanged: (v) {
        if (v != null) setState(() => _category = v);
      },
    ),
    const SizedBox(height: 18),
    ..._descriptionField(context),
  ];

  List<Widget> _locationSection(BuildContext context) => [
    DropdownButtonFormField<String>(
      initialValue: _place,
      key: ValueKey(_place),
      isExpanded: true,
      decoration: const InputDecoration(
        labelText: 'آخر مكان / مكان العثور',
        prefixIcon: Icon(Icons.location_on_outlined),
      ),
      items: [
        for (final p in campusPlaces.skip(1))
          DropdownMenuItem(value: p, child: Text(p)),
      ],
      onChanged: (v) {
        if (v != null) setState(() => _place = v);
      },
    ),
    const SizedBox(height: 18),
    OutlinedButton.icon(
      onPressed: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _date,
          firstDate: DateTime(2020),
          lastDate: DateTime.now(),
        );
        if (date != null && mounted) {
          setState(() => _date = date);
        }
      },
      icon: const Icon(Icons.calendar_month_outlined),
      label: Text('التاريخ: ${shortDate(_date)}'),
    ),
    const SizedBox(height: 18),
    TextFormField(
      controller: _color,
      maxLength: 40,
      decoration: const InputDecoration(labelText: 'اللون — اختياري'),
    ),
  ];

  List<Widget> _verificationSection(BuildContext context) => [
    if (_kind == ReportKind.found) ...[
      const SectionTitle('خلّي التسليم لصاحبها فعلًا'),
      const SoftCard(
        child: Text(
          'سؤال التحقق ظاهر للجميع، لكن إجابته والعلامة السرية مش بيظهروا في الإعلان. ما تكتبش العلامة نفسها داخل السؤال.',
          style: TextStyle(fontSize: 12, height: 1.8),
        ),
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _question,
        maxLength: 250,
        maxLines: 2,
        decoration: const InputDecoration(
          labelText: 'سؤال التحقق',
          hintText: 'إيه العلامة الموجودة خلف العلبة؟',
        ),
        validator: (v) => v == null || v.trim().length < 8
            ? 'اكتب سؤالًا واضحًا من 8 أحرف على الأقل'
            : null,
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _private,
        maxLength: 500,
        maxLines: 2,
        decoration: const InputDecoration(
          labelText: 'العلامة السرية — لك أنت فقط',
          prefixIcon: Icon(Icons.lock_outline),
        ),
        validator: (v) => v == null || v.trim().length < 3
            ? 'اكتب علامة تقدر تراجع بها الطلبات'
            : null,
      ),
    ],
  ];

  List<Widget> _descriptionField(BuildContext context) => [
    TextFormField(
      controller: _description,
      maxLines: 4,
      maxLength: 2000,
      decoration: const InputDecoration(
        labelText: 'وصف يساعدنا نلاقيه',
        alignLabelWithHint: true,
        hintText: 'الماركة، الشكل، والمكان التقريبي… بدون علامة الملكية السرية',
      ),
      validator: (v) => v == null || v.trim().length < 10
          ? 'اكتب وصفًا من 10 أحرف على الأقل'
          : null,
    ),
  ];
  List<Widget> _introduction(BuildContext context) => [
    const Text(
      'خطوة منك، تفرق مع حد.',
      style: TextStyle(fontSize: 27, fontWeight: FontWeight.w700),
    ),
    const SizedBox(height: 8),
    const Text(
      'اكتب التفاصيل العامة، وسيب علامة مميزة للتحقق من صاحب الغرض.',
      style: TextStyle(height: 1.8, fontSize: 13),
    ),
    const SizedBox(height: 20),
    SegmentedButton<ReportKind>(
      segments: const [
        ButtonSegment(
          value: ReportKind.lost,
          icon: Icon(Icons.search_rounded),
          label: Text('ضاع مني'),
        ),
        ButtonSegment(
          value: ReportKind.found,
          icon: Icon(Icons.volunteer_activism_outlined),
          label: Text('لقيت حاجة'),
        ),
      ],
      selected: {_kind},
      onSelectionChanged: _submitting
          ? null
          : (v) => setState(() => _kind = v.first),
    ),
    const SizedBox(height: 22),
  ];

  List<Widget> _submitSection(BuildContext context) => [
    if (widget.c.error != null)
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Text(
          widget.c.error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
      ),
    const SizedBox(height: 20),
    FilledButton.icon(
      onPressed: _submitting || widget.c.busy || _picking ? null : _publish,
      icon: const Icon(Icons.campaign_outlined),
      label: Text(_submitting ? 'جاري النشر…' : 'انشر البلاغ'),
    ),
    const SizedBox(height: 12),
    Text(
      'البلاغات محفوظة على جهازك وتظهر لحسابات التجربة عليه.',
      textAlign: TextAlign.center,
      style: const TextStyle(fontSize: 11, height: 1.8),
    ),
  ];
}
