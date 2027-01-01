import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/app_constants.dart';
import 'core/l10n/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'data/local/database_helper.dart';
import 'data/providers/app_providers.dart';

class ChittorTechLegalApp extends ConsumerStatefulWidget {
  const ChittorTechLegalApp({super.key});

  @override
  ConsumerState<ChittorTechLegalApp> createState() => _ChittorTechLegalAppState();
}

class _ChittorTechLegalAppState extends ConsumerState<ChittorTechLegalApp> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await DatabaseHelper.instance.initialize();
      if (mounted) {
        await loadPersistedPreferences(ref);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(languageProvider);
    final isHindi = lang == AppLanguage.hi;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.systemOverlayStyle,
      child: MaterialApp.router(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(isHindi: isHindi),
        themeMode: ThemeMode.light,
        locale: Locale(isHindi ? 'hi' : 'en', 'IN'),
        supportedLocales: const [
          Locale('en', 'IN'),
          Locale('hi', 'IN'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        routerConfig: appRouter,
      ),
    );
  }
}
