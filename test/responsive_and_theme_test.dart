import 'dart:io';
import 'package:chittortech_police_legal_assistant/app.dart';
import 'package:chittortech_police_legal_assistant/core/l10n/app_strings.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/providers/app_providers.dart';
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
    const Size(320, 568),
    const Size(360, 640),
    const Size(360, 800),
    const Size(393, 873),
    const Size(412, 915),
    const Size(480, 960),
  ];

  for (final size in viewports) {
    testWidgets(
      'Renders 5-tab shell without overflow at ${size.width.toInt()}x${size.height.toInt()} (EN Light)',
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
          if (find.text('ChittorTech IPC BNS Guide').evaluate().isNotEmpty) break;
        }

        expect(find.text('ChittorTech IPC BNS Guide'), findsOneWidget);
        expect(find.text('Home'), findsOneWidget);
        expect(find.text('Converter'), findsOneWidget);
        expect(find.text('Changes'), findsOneWidget);
        expect(find.text('Quick Book'), findsOneWidget);
        expect(find.text('Situations'), findsOneWidget);
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Hindi Dark Mode with 1.3x text scale renders 5 tabs cleanly at 320x568',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith((ref) => AppLanguage.hi),
          themeModeProvider.overrideWith((ref) => ThemeMode.dark),
        ],
        child: MediaQuery(
          data: const MediaQueryData(textScaler: TextScaler.linear(1.3)),
          child: const ChittorTechLegalApp(),
        ),
      ),
    );
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      if (find.text('चित्तौड़टेक आईपीसी बीएनएस गाइड').evaluate().isNotEmpty) break;
    }

    expect(find.text('चित्तौड़टेक आईपीसी बीएनएस गाइड'), findsOneWidget);
    expect(find.text('होम'), findsOneWidget);
    expect(find.text('परिवर्तक'), findsOneWidget);
    expect(find.text('बदलाव'), findsOneWidget);
    expect(find.text('क्विक बुक'), findsOneWidget);
    expect(find.text('स्थितियाँ'), findsOneWidget);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
