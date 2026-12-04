import 'package:laqeitaha/widgets/common.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../theme/app_theme.dart';

class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen(this.controller, {super.key});
  final LaqeitahaController controller;
  @override
  State<WelcomeScreen> createState() => _WelcomeState();
}

class _WelcomeState extends State<WelcomeScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController(), _campus = TextEditingController();
  @override
  void initState() {
    super.initState();
    _name.text = widget.controller.name;
    if (widget.controller.campus != 'جامعتي') {
      _campus.text = widget.controller.campus;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _campus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const SizedBox(height: 20),
              const Brand(large: true),
              const SizedBox(height: 32),
              _illustration(context),
              const SizedBox(height: 28),
              const Text(
                'ضاعت منك؟\nممكن تكون هنا.',
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'مكان واحد لمفقودات وموجودات الجامعة. بلّغ، دور، وساعد الحاجة ترجع لصاحبها.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.8,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              _profileForm(context),
              const SizedBox(height: 16),

              Text(
                'حساب تجربة محلي. بلاغاتك محفوظة على هذا الجهاز.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  Widget _illustration(BuildContext context) => Container(
    height: 210,
    decoration: BoxDecoration(
      color: petrol,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        for (final size in [140.0, 210.0, 290.0])
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: heroForeground.withValues(alpha: .13)),
            ),
          ),
        Transform.rotate(
          angle: -.2,
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: welcomeTile,
              borderRadius: BorderRadius.circular(28),
            ),
            child: const Icon(Icons.key_rounded, size: 64, color: petrol),
          ),
        ),
        const Positioned(
          left: 24,
          top: 24,
          child: StatusPill('رجعت لصاحبها ✓'),
        ),
        const Positioned(
          bottom: 15,
          child: Text(
            'كل حاجة ليها صاحب. وكلنا نقدر نساعد.',
            style: TextStyle(color: heroForeground, fontSize: 12),
          ),
        ),
      ],
    ),
  );

  Widget _profileForm(BuildContext context) => Form(
    key: _form,
    child: Column(
      children: [
        TextFormField(
          controller: _name,
          maxLength: 50,
          decoration: const InputDecoration(
            labelText: 'نناديك بإيه؟',
            prefixIcon: Icon(Icons.person_outline_rounded),
          ),
          validator: (v) => v == null || v.trim().isEmpty ? 'اكتب اسمك' : null,
        ),
        const SizedBox(height: 10),
        TextFormField(
          controller: _campus,
          maxLength: 80,
          decoration: const InputDecoration(
            labelText: 'اسم الجامعة',
            prefixIcon: Icon(Icons.school_outlined),
          ),
          validator: (v) =>
              v == null || v.trim().isEmpty ? 'اكتب اسم الجامعة' : null,
        ),
        const SizedBox(height: 8),
        if (widget.controller.error != null)
          Text(
            widget.controller.error!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: widget.controller.busy
                ? null
                : () {
                    if (_form.currentState!.validate()) {
                      widget.controller.finishWelcome(_name.text, _campus.text);
                    }
                  },
            icon: const Icon(Icons.arrow_forward_rounded),
            label: Text(widget.controller.busy ? 'لحظة واحدة…' : 'يلا نلاقيها'),
          ),
        ),
      ],
    ),
  );
}
