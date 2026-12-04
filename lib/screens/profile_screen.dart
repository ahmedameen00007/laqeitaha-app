import 'package:laqeitaha/widgets/common.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../providers/board_controller.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen(this.c, {super.key});
  final LaqeitahaController c;
  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
    children: [
      _identity(context),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: c.busy ? null : () => context.push('/accounts'),
        icon: const Icon(Icons.switch_account_outlined),
        label: const Text('تبديل الحساب / إضافة حساب تجربة'),
      ),
      const SizedBox(height: 18),
      Row(
        children: [
          Expanded(
            child: _stat(
              context,
              '${c.mine.length}',
              'بلاغاتي',
              Icons.layers_outlined,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _stat(
              context,
              '${c.mine.where((r) => r.status == 'returned').length}',
              'رجعت لأصحابها',
              Icons.handshake_outlined,
            ),
          ),
        ],
      ),
      const SectionTitle('على مزاجك'),
      _preferences(context),
      const SectionTitle('Genia'),
      ListTile(
        leading: const Icon(Icons.auto_awesome),
        title: const Text('البحث بوصف الغرض — Genia'),
        subtitle: const Text('بحث بالوصف في بلاغات الجهاز'),
        onTap: () => context.push('/ai-search'),
      ),
      ListTile(
        leading: const Icon(Icons.key_outlined),
        title: const Text('إعداد Genia ومفاتيحه'),
        onTap: () => context.push('/genia-settings'),
      ),

      ...[const SectionTitle('جرّب الفكرة'), _examples(context)],
      const SectionTitle('نسهّل الرجوع، ونحافظ على الخصوصية'),
      const SoftCard(
        child: Text(
          'ما تنشرش رقم كارنيه كامل أو علامة الملكية السرية. استلم وسلّم في مكان عام داخل الجامعة، وبعد التأكد من التفاصيل. المطابقة اقتراح، وصاحب البلاغ هو اللي بيراجع الطلب.\n\nلقّيتها · الإصدار 1.1',
          style: TextStyle(fontSize: 12, height: 1.9),
        ),
      ),
    ],
  );
  Widget _stat(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) => SoftCard(
    child: Column(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11),
        ),
      ],
    ),
  );
  Future<void> _editProfile(BuildContext context) async {
    final name = TextEditingController(text: c.name),
        campus = TextEditingController(text: c.campus);
    final form = GlobalKey<FormState>();
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('بياناتك'),
        content: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: name,
                  maxLength: 50,
                  decoration: const InputDecoration(labelText: 'الاسم'),
                  validator: (v) => v!.trim().isEmpty ? 'اكتب الاسم' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: campus,
                  maxLength: 80,
                  decoration: const InputDecoration(labelText: 'الجامعة'),
                  validator: (v) => v!.trim().isEmpty ? 'اكتب الجامعة' : null,
                ),
              ],
            ),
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
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (result == true) await c.finishWelcome(name.text, campus.text);
    // Dialog transition must release its text fields before controllers dispose.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    name.dispose();
    campus.dispose();
  }

  Widget _identity(BuildContext context) => SoftCard(
    child: Row(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: Theme.of(context).colorScheme.primaryContainer,
          child: const Icon(Icons.person_rounded, size: 34),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                c.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(c.campus),
            ],
          ),
        ),
        IconButton(
          tooltip: 'تعديل الملف',
          onPressed: () => _editProfile(context),
          icon: const Icon(Icons.edit_outlined),
        ),
      ],
    ),
  );

  Widget _preferences(BuildContext context) => SoftCard(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Column(
      children: [
        SwitchListTile(
          title: const Text('الوضع الليلي'),
          secondary: const Icon(Icons.dark_mode_outlined),
          value: c.dark,
          onChanged: c.busy ? null : c.setDark,
        ),
        ListTile(
          leading: const Icon(Icons.notifications_outlined),
          title: const Text('التنبيهات داخل التطبيق'),
          subtitle: const Text('تطابقات وطلبات استلام وتحديثات الحالة'),
          trailing: const Icon(Icons.chevron_left),
          onTap: () => context.push('/updates'),
        ),
      ],
    ),
  );

  Widget _examples(BuildContext context) => SoftCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'بيانات عرض اختيارية ومعلّمة بوضوح، وليست بلاغات طلاب حقيقية.',
          style: TextStyle(fontSize: 12, height: 1.8),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: c.busy ? null : c.loadExamples,
          icon: const Icon(Icons.science_outlined),
          label: const Text('إضافة بلاغات تجريبية'),
        ),
        if (c.reports.any((r) => r.isSample))
          TextButton(
            onPressed: c.busy ? null : c.removeExamples,
            child: const Text('إزالة البيانات التجريبية'),
          ),
      ],
    ),
  );
}
