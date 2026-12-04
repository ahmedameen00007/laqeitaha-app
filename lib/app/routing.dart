import 'package:laqeitaha/widgets/common.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../providers/board_controller.dart';
import '../screens/report_detail.dart';
import '../screens/claim_form.dart';
import '../models/board_models.dart';
import '../screens/campus_places_screen.dart';
import '../providers/app_providers.dart';
import '../screens/report_form.dart';
import '../screens/accounts_screen.dart';
import '../screens/ai_search_screen.dart';
import '../screens/campus_shell.dart';
import '../screens/explore_screen.dart';
import '../screens/genia_settings_screen.dart';
import '../screens/matches_screen.dart';
import '../screens/my_reports_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/updates_screen.dart';
import '../screens/welcome_screen.dart';

class BoardView extends ConsumerWidget {
  const BoardView({super.key, required this.builder});
  final Widget Function(LaqeitahaController controller) builder;
  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      builder(ref.watch(boardControllerProvider));
}

final campusRouterProvider = Provider<GoRouter>((ref) {
  final controller = ref.watch(boardControllerProvider.notifier);
  final router = GoRouter(
    initialLocation: '/explore',
    refreshListenable: controller,
    redirect: (context, state) {
      final path = state.uri.path;
      // AI key settings are public; domain pages require completed onboarding.
      if (path == '/genia-settings') return null;
      if (!controller.ready) return path == '/loading' ? null : '/loading';
      if (controller.onboarding) return path == '/welcome' ? null : '/welcome';
      if (path == '/loading' || path == '/welcome') return '/explore';
      return null;
    },
    routes: [
      GoRoute(
        path: '/loading',
        builder: (_, _) => BoardView(builder: (c) => StartupScreen(c)),
      ),
      GoRoute(
        path: '/welcome',
        builder: (_, _) => BoardView(builder: (c) => WelcomeScreen(c)),
      ),
      GoRoute(path: '/accounts', builder: (_, _) => const AccountsScreen()),
      GoRoute(path: '/ai-search', builder: (_, _) => const AiSearchScreen()),
      GoRoute(
        path: '/genia-settings',
        builder: (_, _) => const GeniaSettingsScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) =>
            BoardView(builder: (c) => CampusShell(c, navigationShell: shell)),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/explore',
                builder: (_, _) => BoardView(builder: (c) => ExploreScreen(c)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/matches',
                builder: (_, _) => BoardView(builder: (c) => MatchesScreen(c)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/my-reports',
                builder: (_, _) =>
                    BoardView(builder: (c) => MyReportsScreen(c)),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (_, _) => BoardView(builder: (c) => ProfileScreen(c)),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: '/publish',
        builder: (_, state) => BoardView(
          builder: (c) => ReportForm(
            c,
            initialKind: ReportKind.values
                .where((k) => k.name == state.uri.queryParameters['kind'])
                .firstOrNull,
          ),
        ),
      ),
      GoRoute(
        path: '/places',
        builder: (_, _) => BoardView(builder: (c) => CampusPlacesScreen(c)),
      ),
      GoRoute(
        path: '/updates',
        builder: (_, _) => BoardView(builder: (c) => UpdatesScreen(c)),
      ),
      GoRoute(
        path: '/reports/:id',
        builder: (_, state) => BoardView(
          builder: (c) => ReportDetail(c, state.pathParameters['id']!),
        ),
      ),
      GoRoute(
        path: '/reports/:id/claim',
        builder: (_, state) => BoardView(
          builder: (c) {
            final item = c.report(state.pathParameters['id']!);
            return item == null ? const UnavailableRoute() : ClaimForm(c, item);
          },
        ),
      ),
    ],
    errorBuilder: (_, _) => const UnavailableRoute(),
  );
  ref.onDispose(router.dispose);
  return router;
});

class StartupScreen extends StatelessWidget {
  const StartupScreen(this.controller, {super.key});
  final LaqeitahaController controller;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Brand(large: true),
              const SizedBox(height: 36),
              if (controller.error == null)
                const CircularProgressIndicator()
              else ...[
                Text(controller.error!, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: controller.initialize,
                  child: const Text('إعادة المحاولة'),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class UnavailableRoute extends StatelessWidget {
  const UnavailableRoute({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('الصفحة غير متاحة')),
    body: EmptyBoard(
      title: 'مش لاقيين الصفحة دي',
      body: 'ارجع للبلاغات وحدّث البيانات.',
      label: 'افتح البلاغات',
      action: () => context.go('/explore'),
    ),
  );
}
