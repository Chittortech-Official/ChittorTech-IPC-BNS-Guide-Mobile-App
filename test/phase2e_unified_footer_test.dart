import 'dart:io';
import 'package:chittortech_police_legal_assistant/core/l10n/app_strings.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_theme.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/providers/app_providers.dart';
import 'package:chittortech_police_legal_assistant/features/about/about_developer_screen.dart';
import 'package:chittortech_police_legal_assistant/features/comparison/notable_changes_screen.dart';
import 'package:chittortech_police_legal_assistant/features/converter/converter_screen.dart';
import 'package:chittortech_police_legal_assistant/features/converter/section_detail_screen.dart';
import 'package:chittortech_police_legal_assistant/features/feedback/feedback_screen.dart';
import 'package:chittortech_police_legal_assistant/features/gallery/heritage_gallery_screen.dart';
import 'package:chittortech_police_legal_assistant/features/gratitude/gratitude_screen.dart';
import 'package:chittortech_police_legal_assistant/features/home/home_screen.dart';
import 'package:chittortech_police_legal_assistant/features/settings/settings_screen.dart';
import 'package:chittortech_police_legal_assistant/features/user_guide/user_guide_screen.dart';
import 'package:chittortech_police_legal_assistant/shared/widgets/tricolour_developer_footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('chittortech_phase2e_footer_');
    final legalDbPath = '${tempDir.path}/legal.db';
    final userDbPath = '${tempDir.path}/user.db';
    await File('assets/db/chittortech_legal.db').copy(legalDbPath);

    final legalDb = await openDatabase(legalDbPath, readOnly: true);
    final userDb = await openDatabase(
      userDbPath,
      version: 1,
      onCreate: (db, _) => DatabaseHelper.createUserLocalSchema(db),
    );
    await DatabaseHelper.instance.initializeForTesting(
      legalDatabase: legalDb,
      userDatabase: userDb,
      legalDbPath: legalDbPath,
    );
  });

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  final drawerScreens = <(String, Widget)>[
    ('AboutDeveloperScreen', const AboutDeveloperScreen()),
    ('FeedbackScreen', const FeedbackScreen()),
    ('UserGuideScreen', const UserGuideScreen()),
    ('GratitudeScreen', const GratitudeScreen()),
    ('HeritageGalleryScreen', const HeritageGalleryScreen()),
    ('SettingsScreen', const SettingsScreen()),
  ];

  for (final entry in drawerScreens) {
    testWidgets('${entry.$1} includes single shared TricolourDeveloperFooter in EN & HI',
        (tester) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      for (final lang in [AppLanguage.en, AppLanguage.hi]) {
        await tester.pumpWidget(
          ProviderScope(
            key: ValueKey('${entry.$1}_${lang.name}'),
            overrides: [
              languageProvider.overrideWith((ref) => lang),
              notableChangesProvider.overrideWith((ref) async => const []),
            ],
            child: MaterialApp(
              theme: AppTheme.light(isHindi: lang == AppLanguage.hi),
              home: entry.$2,
            ),
          ),
        );
        await tester.pump();
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
        await tester.pumpAndSettle();

        final expectedLine = lang == AppLanguage.hi
            ? 'चित्तौड़गढ़ में निर्मित। भारत के लिए समर्पित।'
            : 'Made in Chittorgarh. Built for India.';
        await tester.scrollUntilVisible(
          find.text(expectedLine),
          500,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text(expectedLine), findsOneWidget);
        expect(find.byType(TricolourDeveloperFooter), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('Primary legal screens do NOT include TricolourDeveloperFooter',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final excluded = <(String, Widget)>[
      ('HomeScreen', const HomeScreen()),
      ('ConverterScreen', const ConverterScreen()),
      ('NotableChangesScreen', const NotableChangesScreen()),
      ('SectionDetailScreen', const SectionDetailScreen(sectionId: 'BNS_2023_303')),
    ];

    for (final entry in excluded) {
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey('excl_${entry.$1}'),
          overrides: [
            languageProvider.overrideWith((ref) => AppLanguage.en),
            notableChangesProvider.overrideWith((ref) async => const []),
          ],
          child: MaterialApp(
            theme: AppTheme.light(isHindi: false),
            home: entry.$2,
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
      await tester.pump();
      expect(find.byType(TricolourDeveloperFooter), findsNothing);
      expect(tester.takeException(), isNull);
    }
  });
}

