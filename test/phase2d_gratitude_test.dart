import 'dart:io';
import 'package:chittortech_police_legal_assistant/app.dart';
import 'package:chittortech_police_legal_assistant/core/constants/app_constants.dart';
import 'package:chittortech_police_legal_assistant/core/l10n/app_strings.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_theme.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/providers/app_providers.dart';
import 'package:chittortech_police_legal_assistant/features/gratitude/gratitude_data.dart';
import 'package:chittortech_police_legal_assistant/features/gratitude/gratitude_screen.dart';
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
    tempDir = await Directory.systemTemp.createTemp('chittortech_phase2d_');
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

  test('Senior officers list preserves approved names, order, and 5 bilingual paragraphs each',
      () {
    expect(gratitudeSeniorOfficers.length, 3);
    expect(
      gratitudeSeniorOfficers.map((o) => o.nameEn).toList(),
      const [
        'Shri Dharmendra Singh Yadav, IPS',
        'Shri Gajendra Singh Jodha, RPS',
        'Shri Kartikeya Verma, IPS',
      ],
    );
    for (final officer in gratitudeSeniorOfficers) {
      expect(officer.parasEn.length, 5);
      expect(officer.parasHi.length, 5);
      expect(officer.nameHi, isNotEmpty);
      expect(officer.roleEn, isNotEmpty);
      expect(officer.roleHi, isNotEmpty);
    }
    final yadav = gratitudeSeniorOfficers
        .firstWhere((o) => o.id == 'dharmendra-singh-yadav');
    expect(yadav.roleEn, 'Senior Superintendent of Police, Chittorgarh');
    expect(yadav.roleHi, 'वरिष्ठ पुलिस अधीक्षक, चित्तौड़गढ़');
    final verma = gratitudeSeniorOfficers
        .firstWhere((o) => o.id == 'kartikeya-verma');
    expect(verma.roleEn, 'IPS');
    expect(verma.roleHi, 'आईपीएस');
    expect(verma.roleEn.toLowerCase(), isNot(contains('probation')));
    expect(verma.roleEn.toLowerCase(), isNot(contains('trainee')));
    expect(verma.roleHi, isNot(contains('प्रशिक्षु')));
  });

  testWidgets('Drawer has single Gratitude entry that navigates offline to GratitudeScreen',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [notableChangesProvider.overrideWith((ref) async => const [])],
        child: const ChittorTechLegalApp(),
      ),
    );
    await tester.pump();
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump();
      if (find.byIcon(Icons.menu_rounded).evaluate().isNotEmpty) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 450)));
        await tester.pump();
        break;
      }
    }

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Gratitude'), findsOneWidget);
    expect(find.text('Guidance & Acknowledgement'), findsNothing);
    expect(find.text('Gallery'), findsOneWidget);

    await tester.tap(find.text('Gratitude'));
    await tester.pumpAndSettle();

    expect(find.byType(GratitudeScreen), findsOneWidget);
    expect(find.text('Acknowledging Chittorgarh Police'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('GratitudeScreen renders all English sections, expandable officers, disclaimer & footer',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [languageProvider.overrideWith((ref) => AppLanguage.en)],
        child: MaterialApp(
          theme: AppTheme.light(isHindi: false),
          home: const GratitudeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Acknowledging Chittorgarh Police'), findsOneWidget);
    expect(find.text('With respect, appreciation, and gratitude.'), findsOneWidget);
    expect(find.byIcon(Icons.account_balance_outlined), findsNothing);
    final enEmblems = tester.widgetList<Image>(find.byType(Image)).where((img) {
      final provider = img.image;
      return provider is AssetImage &&
          provider.assetName == AppConstants.rajasthanPoliceEmblemAsset;
    }).toList();
    expect(enEmblems.length, 3);

    await tester.scrollUntilVisible(
      find.text('Shri Dharmendra Singh Yadav, IPS'),
      300,
    );
    expect(find.text('Shri Dharmendra Singh Yadav, IPS'), findsOneWidget);
    expect(
      find.text('Senior Superintendent of Police, Chittorgarh'),
      findsOneWidget,
    );
    expect(find.text('Superintendent of Police, Chittorgarh'), findsNothing);

    // Expand second officer and verify paragraph expansion works cleanly
    final secondToggle = find.byKey(const Key('officer_toggle_gajendra-singh-jodha'));
    await tester.scrollUntilVisible(secondToggle, 300);
    await tester.tap(secondToggle);
    await tester.pumpAndSettle();
    expect(
      find.textContaining('Chittorgarh is fortunate to have an officer'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(find.text('Shri Kartikeya Verma, IPS'), 300);
    expect(find.text('Shri Kartikeya Verma, IPS'), findsOneWidget);
    expect(find.text('IPS'), findsOneWidget);
    expect(find.textContaining('Probationer'), findsNothing);
    expect(find.textContaining('Trainee'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('A Shared Journey of Digital Innovation'),
      300,
    );
    expect(find.textContaining('Digital Jan Sunwai Portal'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Our Gratitude Extends to Every Rank'),
      300,
    );
    expect(find.text('Our Gratitude Extends to Every Rank'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('— Team ChittorTech'), 300);
    expect(find.text('— Team ChittorTech'), findsOneWidget);
    expect(
      find.textContaining('does not constitute or imply any official partnership'),
      findsOneWidget,
    );

    await tester.scrollUntilVisible(find.byType(TricolourDeveloperFooter), 300);
    expect(find.byType(TricolourDeveloperFooter), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('GratitudeScreen renders complete Hindi localization without overflow',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [languageProvider.overrideWith((ref) => AppLanguage.hi)],
        child: MaterialApp(
          theme: AppTheme.light(isHindi: true),
          home: const GratitudeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('आभार'), findsOneWidget);
    expect(find.text('चित्तौड़गढ़ पुलिस के प्रति सादर आभार'), findsOneWidget);
    expect(find.byIcon(Icons.account_balance_outlined), findsNothing);
    final hiEmblems = tester.widgetList<Image>(find.byType(Image)).where((img) {
      final provider = img.image;
      return provider is AssetImage &&
          provider.assetName == AppConstants.rajasthanPoliceEmblemAsset;
    }).toList();
    expect(hiEmblems.length, 3);

    await tester.scrollUntilVisible(
      find.text('श्री धर्मेन्द्र सिंह यादव, आईपीएस (IPS)'),
      300,
    );
    expect(find.text('श्री धर्मेन्द्र सिंह यादव, आईपीएस (IPS)'), findsOneWidget);
    expect(find.text('वरिष्ठ पुलिस अधीक्षक, चित्तौड़गढ़'), findsOneWidget);
    expect(find.text('पुलिस अधीक्षक, चित्तौड़गढ़'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('श्री कार्तिकेय वर्मा, आईपीएस (IPS)'),
      300,
    );
    expect(find.text('श्री कार्तिकेय वर्मा, आईपीएस (IPS)'), findsOneWidget);
    expect(find.text('आईपीएस'), findsOneWidget);
    expect(find.textContaining('प्रशिक्षु'), findsNothing);

    await tester.scrollUntilVisible(
      find.text('डिजिटल नवाचार की साझा यात्रा'),
      300,
    );
    expect(find.textContaining('डिजिटल जनसुनवाई पोर्टल'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('— टीम चित्तौड़टेक'), 300);
    expect(find.text('— टीम चित्तौड़टेक'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

