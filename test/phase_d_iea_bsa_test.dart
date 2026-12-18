import 'dart:io';
import 'package:chittortech_police_legal_assistant/app.dart';
import 'package:chittortech_police_legal_assistant/core/constants/legal_domain.dart';
import 'package:chittortech_police_legal_assistant/core/utils/date_formatter.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/legal_repository.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/situation_repository.dart';
import 'package:chittortech_police_legal_assistant/shared/widgets/premium_ui_components.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;
  late Database legalDb;
  late Database userDb;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('chittortech_phase_d_');
    final legalDbPath = '${tempDir.path}/legal_phase_d.db';
    final userDbPath = '${tempDir.path}/user.db';
    await File('tools/legal_pipeline/staging/chittortech_legal_phase_d_staging.db')
        .copy(legalDbPath);

    legalDb = await openDatabase(legalDbPath, readOnly: true);
    userDb = await openDatabase(
      userDbPath,
      version: 2,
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

  test('Phase D dataset has 2364 sections, 1294 correspondences, and 18 Evidence situations', () async {
    final legalRepo = LegalRepository(legalDb: legalDb);
    final sitRepo = SituationRepository(legalDb: legalDb);

    final offChanges = await legalRepo.getAllCorrespondencesWithComparisons(
      domain: LegalDomain.offences,
    );
    final procChanges = await legalRepo.getAllCorrespondencesWithComparisons(
      domain: LegalDomain.procedure,
    );
    final evChanges = await legalRepo.getAllCorrespondencesWithComparisons(
      domain: LegalDomain.evidence,
    );

    expect(offChanges.length, 576);
    expect(procChanges.length, 537);
    expect(evChanges.length, 181);

    final offSits = await sitRepo.searchSituations('', domain: LegalDomain.offences);
    final procSits = await sitRepo.searchSituations('', domain: LegalDomain.procedure);
    final evSits = await sitRepo.searchSituations('', domain: LegalDomain.evidence);

    expect(offSits.length, 6);
    expect(procSits.length, 17);
    expect(evSits.length, 18);
    expect(evSits.every((s) => s.titleHi != null && s.titleHi!.isNotEmpty), isTrue);
  });

  test('IEA <-> BSA bidirectional lookup, Hindi content, and FTS5 search work offline', () async {
    final legalRepo = LegalRepository(legalDb: legalDb);

    final iea65b = await legalRepo.searchSectionsWithMappingsPaged(
      '65B',
      actFilter: 'IEA_1872',
      limit: 10,
    );
    expect(iea65b.items, isNotEmpty);
    expect(iea65b.items.first.section.actCode, 'IEA_1872');
    expect(iea65b.items.first.section.sectionNumber, '65B');
    expect(iea65b.items.first.section.legalTextHi, isNotNull);
    expect(
      iea65b.items.first.correspondences.any(
        (c) => c.targetSection?.actCode == 'BSA_2023' && c.targetSection?.sectionNumber == '63',
      ),
      isTrue,
    );

    final bsa63 = await legalRepo.searchSectionsWithMappingsPaged(
      '63',
      actFilter: 'BSA_2023',
      limit: 10,
    );
    expect(bsa63.items, isNotEmpty);
    expect(bsa63.items.first.section.actCode, 'BSA_2023');
    expect(bsa63.items.first.section.sectionNumber, '63');
    expect(bsa63.items.first.section.legalTextHi, isNotNull);
    expect(
      bsa63.items.first.correspondences.any(
        (c) => c.sourceSection?.actCode == 'IEA_1872' && c.sourceSection?.sectionNumber == '65B',
      ),
      isTrue,
    );

    final hindiEvd = await legalRepo.searchSectionsWithMappingsPaged(
      'साक्ष्य',
      actFilter: 'BSA_2023',
      limit: 20,
    );
    expect(hindiEvd.items, isNotEmpty);
    expect(DateFormatter.formatDisplayDate('2024-07-01'), '01/07/2024');
  });

  testWidgets('Tab-specific controls: LegalDomainSelector is only on Converter; compact AppBar titles work',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ChittorTechLegalApp()));
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      if (find.byIcon(Icons.menu_rounded).evaluate().isNotEmpty) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
        await tester.pump();
        break;
      }
    }

    expect(find.text('IPC / BNS Converter'), findsOneWidget);
    expect(find.byType(LegalDomainSelector), findsOneWidget);

    await tester.tap(find.text('Evidence').first);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('IEA / BSA Converter'), findsOneWidget);
    expect(find.text('IEA → BSA'), findsOneWidget);
    expect(find.text('BSA → IEA'), findsOneWidget);

    await tester.tap(find.text('Changes').first);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('IEA / BSA Changes'), findsOneWidget);
    expect(find.byType(LegalDomainSelector), findsNothing);

    await tester.tap(find.text('Situations').first);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 150)));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('IEA / BSA Situations'), findsOneWidget);
    expect(find.byType(LegalDomainSelector), findsNothing);
  });
}

