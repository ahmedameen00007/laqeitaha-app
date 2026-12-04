import 'package:laqeitaha/widgets/common.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../providers/board_controller.dart';
import '../theme/app_theme.dart';
import '../app/navigation.dart';

class CampusShell extends StatelessWidget {
  const CampusShell(
    this.controller, {
    super.key,
    required this.navigationShell,
  });
  final LaqeitahaController controller;
  final StatefulNavigationShell navigationShell;
  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 80,
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Brand(),
        ),
        actions: [
          IconButton(
            tooltip: 'تبديل الحساب',
            onPressed: c.busy ? null : () => context.push('/accounts'),
            icon: const Icon(Icons.switch_account_outlined),
          ),
          IconButton(
            tooltip: 'التنبيهات',
            onPressed: () {
              context.push('/updates');
            },
            icon: Badge(
              isLabelVisible: c.unread > 0,
              label: Text('${c.unread}'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            if (c.error != null)
              MaterialBanner(
                content: Text(c.error!, style: const TextStyle(fontSize: 12)),
                actions: [
                  TextButton(
                    onPressed: c.busy ? null : c.refresh,
                    child: const Text('إعادة المحاولة'),
                  ),
                  TextButton(
                    onPressed: c.clearError,
                    child: const Text('إغلاق'),
                  ),
                ],
              ),

            Container(
              width: double.infinity,
              color: Theme.of(context).colorScheme.primaryContainer
                  .withValues(alpha: .45),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
              child: const Text(
                'وضع محلي • البلاغات محفوظة على هذا الجهاز فقط',
                style: TextStyle(fontSize: 11),
              ),
            ),
            if (c.busy) const LinearProgressIndicator(minHeight: 2),
            Expanded(child: navigationShell),
          ],
        ),
      ),
      floatingActionButton:
          navigationShell.currentIndex == 0 || navigationShell.currentIndex == 2
          ? FloatingActionButton.extended(
              backgroundColor: orange,
              foregroundColor: onOrange,
              tooltip: 'إضافة بلاغ',
              onPressed: c.busy ? null : () => composeReport(context, c),
              icon: const Icon(Icons.add_rounded),
              label: const Text('بلّغ عن غرض'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationShell.currentIndex,
        onDestinationSelected: (i) => navigationShell.goBranch(i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.travel_explore_outlined),
            selectedIcon: Icon(Icons.travel_explore_rounded),
            label: 'استكشف',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'التطابقات',
          ),
          NavigationDestination(
            icon: Icon(Icons.layers_outlined),
            selectedIcon: Icon(Icons.layers_rounded),
            label: 'بلاغاتي',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
