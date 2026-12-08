import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/app_localizations.dart';
import 'core/routing/app_router.dart';
import 'core/theme/heritage_theme.dart';
import 'features/auth/presentation/auth_controller.dart';

class HeritageHubApp extends ConsumerWidget {
  const HeritageHubApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final lang = ref.watch(languageProvider);
    final isDark = ref.watch(darkModeProvider);

    return MaterialApp.router(
      title: 'Heritage Hub',
      debugShowCheckedModeBanner: false,
      theme: HeritageTheme.light(),
      darkTheme: HeritageTheme.dark(),
      themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
      locale: lang.locale,
      supportedLocales: const [
        Locale('kn'),
        Locale('en'),
        Locale('hi'),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    );
  }
}
