import 'dart:io';
import 'package:chittortech_police_legal_assistant/app.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/models/legal_section.dart';
import 'package:chittortech_police_legal_assistant/data/models/section_correspondence.dart';
import 'package:chittortech_police_legal_assistant/features/comparison/comparison_screen.dart';
import 'package:chittortech_police_legal_assistant/features/converter/converter_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('chittortech_widget_');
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

  Future<void> pumpUntilHome(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: ChittorTechLegalApp()));
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      if (find.byIcon(Icons.menu_rounded).evaluate().isNotEmpty) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 450)));
        await tester.pump();
        return;
      }
    }
  }

  testWidgets('Converter is default landing screen with 3-tab NavigationBar and no All option',
      (tester) async {
    await pumpUntilHome(tester);

    expect(find.byType(ConverterScreen), findsOneWidget);
    expect(find.text('Home'), findsNothing);
    expect(find.text('All'), findsNothing);
    expect(find.textContaining('IPC → BNS'), findsOneWidget);
    expect(find.textContaining('BNS → IPC'), findsOneWidget);
    expect(find.byIcon(Icons.menu_rounded), findsOneWidget);
    expect(find.text('Converter'), findsOneWidget);
    expect(find.text('Changes'), findsOneWidget);
    expect(find.text('Situations'), findsOneWidget);
  });

  testWidgets('Converter search finds IPC 302 offline', (tester) async {
    await pumpUntilHome(tester);

    await tester.enterText(find.byType(TextField).first, 'IPC 302');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 250)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(
      find.descendant(of: find.byType(Card), matching: find.text('IPC 302')),
      findsAtLeastNWidgets(1),
    );
    expect(find.text('Punishment for murder'), findsAtLeastNWidgets(1));
  });

  testWidgets('Unverified comparison explicitly shows "Comparison pending verification."',
      (tester) async {
    const corr = SectionCorrespondence(
      id: 'CORR_TEST',
      sourceSectionId: 'IPC_1860_302',
      targetSectionId: 'BNS_2023_103_1',
      sourceActCode: 'IPC_1860',
      targetActCode: 'BNS_2023',
      mappingType: MappingType.oneToMany,
      mappingExplanationEn: 'Test explanation',
      sourceEvidence: 'NCRB Sankalan',
      reviewStatus: VerificationStatus.pendingVerification,
      comparison: LegalComparison(
        id: 'COMP_TEST',
        correspondenceId: 'CORR_TEST',
        completenessStatus: 'pending_verification',
        verificationStatus: VerificationStatus.pendingVerification,
      ),
    );

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: ComparisonScreen(correspondence: corr),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Comparison pending verification.'), findsOneWidget);
  });

  testWidgets('Responsive layout renders without overflow on compact 320px screen',
      (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await pumpUntilHome(tester);

    expect(tester.takeException(), isNull);
  });
}
