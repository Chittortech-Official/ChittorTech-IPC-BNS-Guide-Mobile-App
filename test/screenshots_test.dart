import 'dart:io';
import 'package:chittortech_police_legal_assistant/app.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/models/legal_section.dart';
import 'package:chittortech_police_legal_assistant/data/models/section_correspondence.dart';
import 'package:chittortech_police_legal_assistant/features/comparison/comparison_screen.dart';
import 'package:chittortech_police_legal_assistant/features/converter/converter_screen.dart';
import 'package:chittortech_police_legal_assistant/features/quick_book/quick_book_screen.dart';
import 'package:chittortech_police_legal_assistant/features/situation_finder/situation_finder_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('chittortech_shots_');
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

  Future<void> pumpMobile(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(child);
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump();
  }

  testWidgets('Capture Home Screen', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const ProviderScope(child: ChittorTechLegalApp()));
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      if (find.text('ChittorTech IPC BNS Guide').evaluate().isNotEmpty) {
        break;
      }
    }
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/01_home_screen.png'),
    );
  });

  testWidgets('Capture Converter Screen', (tester) async {
    await pumpMobile(
      tester,
      const ProviderScope(child: MaterialApp(home: ConverterScreen())),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/02_converter_screen.png'),
    );
  });

  testWidgets('Capture Quick Book Screen', (tester) async {
    await pumpMobile(
      tester,
      const ProviderScope(child: MaterialApp(home: QuickBookScreen())),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/03_quick_book_screen.png'),
    );
  });

  testWidgets('Capture Situation Finder Screen', (tester) async {
    await pumpMobile(
      tester,
      const ProviderScope(child: MaterialApp(home: SituationFinderScreen())),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/04_situation_finder_screen.png'),
    );
  });

  testWidgets('Capture Comparison Screen', (tester) async {
    const corr = SectionCorrespondence(
      id: 'CORR_IPC302_BNS103_1',
      sourceSectionId: 'IPC_1860_302',
      targetSectionId: 'BNS_2023_103_1',
      sourceActCode: 'IPC_1860',
      targetActCode: 'BNS_2023',
      mappingType: MappingType.oneToMany,
      mappingExplanationEn:
          'IPC Section 302 maps primarily to BNS 103(1) for individual murder, while BNS 103(2) introduces a separate sub-section for murder by a group of five or more persons.',
      sourceEvidence: 'NCRB Sankalan Comparative Table (ncrb.gov.in)',
      reviewStatus: VerificationStatus.pendingVerification,
      comparison: LegalComparison(
        id: 'COMP_IPC302_BNS103_1',
        correspondenceId: 'CORR_IPC302_BNS103_1',
        previousProvisionSummaryEn:
            'IPC Section 302: Punishment for murder (death or life imprisonment, and fine).',
        newProvisionSummaryEn:
            'BNS Section 103(1): Punishment for murder; BNS 103(2) adds group/mob lynching.',
        completenessStatus: 'pending_verification',
        verificationStatus: VerificationStatus.pendingVerification,
      ),
    );

    await pumpMobile(
      tester,
      const ProviderScope(
        child: MaterialApp(home: ComparisonScreen(correspondence: corr)),
      ),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../docs/screenshots/05_comparison_screen.png'),
    );
  });
}

