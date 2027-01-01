import 'dart:io';
import 'package:chittortech_police_legal_assistant/app.dart';
import 'package:chittortech_police_legal_assistant/core/l10n/app_strings.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_theme.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/providers/app_providers.dart';
import 'package:chittortech_police_legal_assistant/features/about/about_developer_screen.dart';
import 'package:chittortech_police_legal_assistant/features/gallery/heritage_gallery_data.dart';
import 'package:chittortech_police_legal_assistant/features/gallery/heritage_gallery_screen.dart';
import 'package:chittortech_police_legal_assistant/features/home/home_screen.dart';
import 'package:chittortech_police_legal_assistant/shared/widgets/tricolour_developer_footer.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('chittortech_phase2c_');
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

  test('All eight heritage gallery entries and offline images exist in exact order',
      () async {
    expect(heritageGalleryEntries.length, 8);
    expect(
      heritageGalleryEntries.map((e) => e.id).toList(),
      const [
        'supreme-court-original',
        'supreme-court-perspective',
        'constitution-manuscript',
        'samvidhan-sadan',
        'new-parliament-india',
        'bombay-high-court',
        'allahabad-high-court',
        'rajasthan-high-court',
      ],
    );

    final paths = <String>{};
    for (final entry in heritageGalleryEntries) {
      expect(paths.add(entry.assetPath), isTrue);
      expect(entry.nameEn, isNotEmpty);
      expect(entry.nameHi, isNotEmpty);
      expect(entry.placeEn, isNotEmpty);
      expect(entry.placeHi, isNotEmpty);
      expect(entry.datesEn, isNotEmpty);
      expect(entry.datesHi, isNotEmpty);
      expect(entry.introEn, isNotEmpty);
      expect(entry.introHi, isNotEmpty);
      expect(entry.significanceEn, isNotEmpty);
      expect(entry.significanceHi, isNotEmpty);
      expect(entry.sourceUrl.startsWith('https://'), isTrue);
      final bytes = await rootBundle.load(entry.assetPath);
      expect(bytes.lengthInBytes, greaterThan(100000));
    }
  });

  testWidgets('Drawer places Gallery right below Guidance & Acknowledgement and opens offline',
      (tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          notableChangesProvider.overrideWith((ref) async => const []),
        ],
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

    final gratitudeY = tester.getTopLeft(find.text('Gratitude')).dy;
    final galleryY = tester.getTopLeft(find.text('Gallery')).dy;
    final settingsY = tester.getTopLeft(find.text('Settings')).dy;
    expect(galleryY, greaterThan(gratitudeY));
    expect(galleryY, lessThan(settingsY));

    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();

    expect(find.text('Indian Legal & Constitutional Heritage'), findsOneWidget);
    expect(find.text('Supreme Court of India — Original Illustration'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Gallery viewer supports fullscreen expansion, navigation, and double-tap zoom',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [languageProvider.overrideWith((ref) => AppLanguage.en)],
        child: MaterialApp(
          theme: AppTheme.light(isHindi: false),
          home: const HeritageGalleryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open fullscreen viewer on first item
    await tester.tap(find.byIcon(Icons.open_in_full_rounded).first);
    await tester.pumpAndSettle();

    expect(find.textContaining('1 of 8'), findsOneWidget);
    expect(find.byType(InteractiveViewer), findsOneWidget);

    final ivBefore = tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    expect(ivBefore.transformationController!.value.getMaxScaleOnAxis(), closeTo(1.0, 0.01));

    // Double-tap zoom in
    final zoomSurface = find.byKey(const Key('gallery_zoom_surface'));
    final center = tester.getCenter(zoomSurface);
    await tester.tapAt(center);
    await tester.pump(const Duration(milliseconds: 50));
    await tester.tapAt(center);
    await tester.pumpAndSettle();

    final ivAfter = tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    expect(ivAfter.transformationController!.value.getMaxScaleOnAxis(), greaterThan(2.0));

    // Step to next artwork resets zoom and updates counter
    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    expect(find.textContaining('2 of 8'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Gallery renders bilingual Hindi content offline cleanly',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [languageProvider.overrideWith((ref) => AppLanguage.hi)],
        child: MaterialApp(
          theme: AppTheme.light(isHindi: true),
          home: const HeritageGalleryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('चित्र दीर्घा'), findsOneWidget);
    expect(find.text('भारतीय विधिक एवं संवैधानिक विरासत'), findsOneWidget);
    expect(find.text('भारत का सर्वोच्च न्यायालय — मूल चित्रण'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AboutDeveloperScreen includes native Tricolour footer while HomeScreen does not',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [languageProvider.overrideWith((ref) => AppLanguage.en)],
        child: MaterialApp(
          theme: AppTheme.light(isHindi: false),
          home: const AboutDeveloperScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final footerFinder = find.byType(TricolourDeveloperFooter);
    expect(footerFinder, findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Made in Chittorgarh. Built for India.'),
      300,
    );
    expect(find.text('Made in Chittorgarh. Built for India.'), findsOneWidget);
    expect(
      find.text('Indian Innovation · Legal Awareness · Digital Empowerment'),
      findsOneWidget,
    );
    expect(find.text('chittortech.in'), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Google Play'), findsOneWidget);
    expect(find.text('Copy link'), findsOneWidget);
    expect(find.text('Back to top'), findsOneWidget);
    expect(find.textContaining('${DateTime.now().year} ChittorTech'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Also verify Hindi footer content inside AboutDeveloperScreen
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('about_hi_scope'),
        overrides: [languageProvider.overrideWith((ref) => AppLanguage.hi)],
        child: MaterialApp(
          theme: AppTheme.light(isHindi: true),
          home: const AboutDeveloperScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('चित्तौड़गढ़ में निर्मित। भारत के लिए समर्पित।'),
      300,
    );
    expect(
      find.text('चित्तौड़गढ़ में निर्मित। भारत के लिए समर्पित।'),
      findsOneWidget,
    );
    expect(find.text('गोपनीयता नीति'), findsOneWidget);

    // Ensure HomeScreen does NOT contain TricolourDeveloperFooter
    await tester.pumpWidget(
      ProviderScope(
        key: const ValueKey('home_en_scope'),
        overrides: [
          languageProvider.overrideWith((ref) => AppLanguage.en),
          notableChangesProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          theme: AppTheme.light(isHindi: false),
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
    await tester.pump();
    expect(find.byType(TricolourDeveloperFooter), findsNothing);
  });
}

