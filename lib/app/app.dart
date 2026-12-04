import 'package:material_ui/material_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/board_controller.dart';
import '../theme/app_theme.dart';
import '../providers/app_providers.dart';
import '../providers/account_providers.dart';
import 'routing.dart';

class LaqeitahaApp extends StatelessWidget {
  const LaqeitahaApp({super.key, this.controller});
  final LaqeitahaController? controller;
  @override
  Widget build(BuildContext context) => ProviderScope(
    overrides: [
      if (controller != null)
        boardControllerProvider.overrideWith((ref) => controller!),
    ],
    child: const _CampusApplication(),
  );
}

class _CampusApplication extends ConsumerWidget {
  const _CampusApplication();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final configuration = ref.watch(accountsProvider);
    if (!configuration.hasValue) {
      return MaterialApp(
        theme: campusTheme(false),
        home: Scaffold(
          body: Center(
            child: configuration.hasError
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(configuration.error.toString()),
                      TextButton(
                        onPressed: () {
                          ref.invalidate(accountsProvider);
                        },
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      );
    }
    final controller = ref.watch(boardControllerProvider);
    ref.watch(bootstrapProvider);
    return MaterialApp.router(
      title: 'لقّيتها',
      debugShowCheckedModeBanner: false,
      theme: campusTheme(false),
      darkTheme: campusTheme(true),
      themeMode: controller.dark ? ThemeMode.dark : ThemeMode.light,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: ref.watch(campusRouterProvider),
    );
  }
}
