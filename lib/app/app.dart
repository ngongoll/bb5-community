import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_localizations.dart';
import 'app_locale_provider.dart';
import 'router.dart';
import 'theme.dart';

// import '../theme/diamond_theme.dart';

class DiamondApp extends ConsumerWidget {
  const DiamondApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final localeController = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: 'Diamond Community',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: localeController.locale,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // theme: B5Theme.light(),
      // darkTheme: B5Theme.dark(),
      themeMode: ThemeMode.system,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
