import 'package:laqeitaha/widgets/common.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/account_providers.dart';
import '../providers/app_providers.dart';
import '../models/app_failure.dart';

class AccountsScreen extends ConsumerStatefulWidget {
  const AccountsScreen({super.key});
  @override
  ConsumerState<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends ConsumerState<AccountsScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is AppFailure ? e.message : 'تعذر تبديل الحساب.',
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts = ref.watch(accountsProvider).requireValue;
    final board = ref.watch(boardControllerProvider);
    final disabled = _busy || board.busy;
    return Scaffold(
      appBar: AppBar(title: const Text('تبديل حساب التجربة')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const SoftCard(
            child: Text(
              'حسابات منفصلة للتجربة على الجهاز، وليست تسجيل دخول جامعيًا. انشر بحساب وبدّل للثاني وابحث عن البلاغ. في الوضع المحلي البلاغات مشتركة على نفس الجهاز فقط.',
              style: TextStyle(height: 1.8),
            ),
          ),
          const SectionTitle('حساباتك على الجهاز'),
          for (final account in accounts.accounts)
            ListTile(
              leading: Icon(
                account.id == accounts.activeId
                    ? Icons.check_circle
                    : Icons.person_outline,
              ),
              title: Text(
                account.id == accounts.activeId && board.name.isNotEmpty
                    ? board.name
                    : account.label,
              ),
              subtitle: Text(
                account.id == accounts.activeId
                    ? 'الحساب الحالي'
                    : 'اضغط للتبديل',
              ),
              onTap: disabled || account.id == accounts.activeId
                  ? null
                  : () => _run(
                      () => ref
                          .read(accountsProvider.notifier)
                          .select(account.id),
                    ),
            ),
          const SectionTitle('أضف حسابًا آخر'),
          Form(
            key: _form,
            child: TextFormField(
              controller: _name,
              maxLength: 50,
              decoration: const InputDecoration(
                labelText: 'اسم الحساب',
                hintText: 'مثلًا: مريم — حساب البحث',
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'اكتب اسم الحساب' : null,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: disabled
                ? null
                : () {
                    if (_form.currentState!.validate()) {
                      _run(
                        () => ref
                            .read(accountsProvider.notifier)
                            .create(_name.text),
                      );
                    }
                  },
            icon: const Icon(Icons.person_add_alt),
            label: const Text('أنشئ الحساب وبدّل إليه'),
          ),
          if (_busy) const LinearProgressIndicator(),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
        ],
      ),
    );
  }
}
