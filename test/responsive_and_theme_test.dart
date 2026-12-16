import 'dart:io';
import 'package:chittortech_police_legal_assistant/app.dart';
import 'package:chittortech_police_legal_assistant/core/l10n/app_strings.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/features/home/home_screen.dart';
import 'package:chittortech_police_legal_assistant/features/settings/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('chittortech_resp_');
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

  final viewports = <Size>[
    const Size(280, 560),
    const Size(320, 568),
    const Size(360, 640),
    const Size(375, 667),
    const Size(393, 873),
    const Size(412, 915),
    const Size(480, 960),
    const Size(600, 960),
    const Size(800, 1280),
  ];

  for (final size in viewports) {
    testWidgets(
      'Renders 4-tab shell without overflow at ${size.width.toInt()}x${size.height.toInt()} (EN Light)',
      (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);

        await tester.pumpWidget(const ProviderScope(child: ChittorTechLegalApp()));
        await tester.pump();
        for (var i = 0; i < 20; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
          await tester.pump();
          if (find.byIcon(Icons.settings_outlined).evaluate().isNotEmpty) break;
        }

        expect(
          find.descendant(of: find.byType(HomeScreen), matching: find.text('IPC BNS Guide')),
          findsOneWidget,
        );
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Converter'), findsAtLeastNWidgets(1));
        expect(find.text('Changes'), findsOneWidget);
        expect(find.text('Situations'), findsAtLeastNWidgets(1));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );
  }

  for (final scale in [1.15, 1.3, 1.5, 2.0]) {
    testWidgets('Hindi Mode with ${scale}x text scale renders cleanly at 320x568',
        (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languageProvider.overrideWith((ref) => AppLanguage.hi),
          ],
          child: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: const ChittorTechLegalApp(),
          ),
        ),
      );
      await tester.pump();
      for (var i = 0; i < 20; i++) {
        await tester.pump(const Duration(milliseconds: 100));
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump();
        if (find.byIcon(Icons.settings_outlined).evaluate().isNotEmpty) break;
      }

      expect(find.text('आईपीसी बीएनएस गाइड'), findsOneWidget);
      expect(find.text('त्वरित संदर्भ'), findsOneWidget);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Light-mode-only enforcement & clean Settings (no Dark Mode or Supabase clutter)',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.dark),
          child: const ChittorTechLegalApp(),
        ),
      ),
    );
    await tester.pump();
    final matApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(matApp.themeMode, ThemeMode.light);
    expect(matApp.darkTheme, isNull);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pump();

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: SettingsScreen()),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump();

    expect(find.text('Dark'), findsNothing);
    expect(find.text('System'), findsNothing);
    expect(find.textContaining('Supabase'), findsNothing);
    expect(find.text('Check for Dataset Updates'), findsNothing);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('हिन्दी (Hindi)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
