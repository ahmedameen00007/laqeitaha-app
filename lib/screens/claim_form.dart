import 'package:laqeitaha/widgets/common.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../theme/app_theme.dart';
import '../models/board_models.dart';
import '../services/board_store.dart';

class ClaimForm extends StatefulWidget {
  const ClaimForm(this.c, this.item, {super.key});
  final LaqeitahaController c;
  final ItemReport item;
  @override
  State<ClaimForm> createState() => _ClaimFormState();
}

class _ClaimFormState extends State<ClaimForm> {
  final _form = GlobalKey<FormState>();
  final _answer = TextEditingController(), _contact = TextEditingController();
  final _attemptId = newItemId();
  bool _consent = false, _sending = false;
  @override
  void dispose() {
    _answer.dispose();
    _contact.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.c,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: const Text('طلب استلام')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Icon(Icons.verified_user_outlined, size: 56, color: petrol),
              const SizedBox(height: 16),
              Text(
                widget.item.title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              SoftCard(
                child: Text(
                  widget.item.question,
                  style: const TextStyle(
                    height: 1.8,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _answer,
                maxLines: 5,
                maxLength: 1500,
                decoration: const InputDecoration(
                  labelText: 'إجابتك ودليل الملكية',
                  alignLabelWithHint: true,
                  hintText:
                      'وصف علامة مميزة، محتويات الغرض، أو تفاصيل ما اتنشرتش…',
                ),
                validator: (v) => v == null || v.trim().length < 8
                    ? 'اكتب تفاصيل كافية من 8 أحرف على الأقل'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contact,
                maxLength: 150,
                decoration: const InputDecoration(
                  labelText: 'وسيلة تواصل خاصة',
                  hintText: 'إيميل الجامعة أو رقم للتنسيق',
                ),
                validator: (v) => v == null || v.trim().length < 5
                    ? 'اكتب وسيلة تواصل واضحة'
                    : null,
              ),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _consent,
                onChanged: _sending
                    ? null
                    : (v) => setState(() => _consent = v ?? false),
                title: const Text(
                  'موافق على مشاركة الإجابة ووسيلة التواصل مع صاحب البلاغ لمراجعة الطلب.',
                  style: TextStyle(fontSize: 12, height: 1.8),
                ),
              ),
              if (widget.c.error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    widget.c.error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: !_consent || _sending || widget.c.busy
                    ? null
                    : () async {
                        if (!_form.currentState!.validate()) return;
                        FocusScope.of(context).unfocus();
                        setState(() => _sending = true);
                        final success = await widget.c.claim(
                          widget.item.id,
                          _answer.text,
                          _contact.text,
                          attemptId: _attemptId,
                        );
                        if (!context.mounted) return;
                        setState(() => _sending = false);
                        if (success) context.pop();
                      },
                child: Text(_sending ? 'جاري إرسال الطلب…' : 'أرسل للمراجعة'),
              ),
              const SizedBox(height: 12),
              const Text(
                'مفيش قبول تلقائي بالـAI. صاحب البلاغ بيراجع الإثبات ويتفق معاك على التسليم.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 12, height: 1.8),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
