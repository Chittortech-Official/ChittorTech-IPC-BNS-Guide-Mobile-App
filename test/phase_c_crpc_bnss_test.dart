import 'dart:io';
import 'package:chittortech_police_legal_assistant/app.dart';
import 'package:chittortech_police_legal_assistant/core/constants/legal_domain.dart';
import 'package:chittortech_police_legal_assistant/core/l10n/app_strings.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_theme.dart';
import 'package:chittortech_police_legal_assistant/core/utils/date_formatter.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/models/legal_section.dart';
import 'package:chittortech_police_legal_assistant/data/models/section_correspondence.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/legal_repository.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/situation_repository.dart';
import 'package:chittortech_police_legal_assistant/features/converter/converter_screen.dart';
import 'package:chittortech_police_legal_assistant/features/user_guide/user_guide_screen.dart';
import 'package:chittortech_police_legal_assistant/shared/widgets/section_mapping_card.dart';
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
    tempDir = await Directory.systemTemp.createTemp('chittortech_phase_c_');
    final legalDbPath = '${tempDir.path}/legal_phase_c.db';
    final userDbPath = '${tempDir.path}/user.db';
    await File('tools/legal_pipeline/staging/chittortech_legal_phase_c_staging.db')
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

  test('Phase C dataset has 2005 sections, 1519 correspondences, and 17 Procedure situations', () async {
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
    expect(evChanges, isEmpty);

    final offSits = await sitRepo.searchSituations('', domain: LegalDomain.offences);
    final procSits = await sitRepo.searchSituations('', domain: LegalDomain.procedure);
    final evSits = await sitRepo.searchSituations('', domain: LegalDomain.evidence);

    expect(offSits.length, 6);
    expect(procSits.length, 17);
    expect(evSits, isEmpty);
    expect(procSits.every((s) => s.titleHi != null && s.titleHi!.isNotEmpty), isTrue);
  });

  test('CrPC <-> BNSS bidirectional lookup, Hindi content, and FTS5 search work offline', () async {
    final legalRepo = LegalRepository(legalDb: legalDb);

    final crpc154 = await legalRepo.searchSectionsWithMappingsPaged(
      'CrPC 154',
      actFilter: 'CRPC_1973',
      limit: 10,
    );
    expect(crpc154.items, isNotEmpty);
    final firSection = crpc154.items.first.section;
    expect(firSection.actCode, 'CRPC_1973');
    expect(firSection.sectionNumber, '154');
    expect(firSection.legalTextHi, isNotNull);
    expect(
      crpc154.items.first.correspondences.any(
        (c) => c.targetSection?.actCode == 'BNSS_2023' && c.targetSection?.sectionNumber == '173',
      ),
      isTrue,
    );

    final bnss173 = await legalRepo.searchSectionsWithMappingsPaged(
      'BNSS 173',
      actFilter: 'BNSS_2023',
      limit: 10,
    );
    expect(bnss173.items, isNotEmpty);
    expect(bnss173.items.first.section.actCode, 'BNSS_2023');
    expect(bnss173.items.first.section.sectionNumber, '173');
    expect(bnss173.items.first.section.legalTextHi, isNotNull);
    expect(
      bnss173.items.first.correspondences.any(
        (c) => c.sourceSection?.actCode == 'CRPC_1973' && c.sourceSection?.sectionNumber == '154',
      ),
      isTrue,
    );

    final hindiBail = await legalRepo.searchSectionsWithMappingsPaged(
      'जमानत',
      actFilter: 'CRPC_1973',
      limit: 20,
    );
    expect(hindiBail.items, isNotEmpty);

    expect(DateFormatter.formatDisplayDate('2024-07-01'), '01/07/2024');
    expect(DateFormatter.formatDisplayDate('2026-12-18'), '18/12/2026');
  });

  testWidgets('Converter UI hides Filters button and Showing X of Y provisions across domains',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: ChittorTechLegalApp()));
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump();
      if (find.byType(ConverterScreen).evaluate().isNotEmpty) break;
    }

    expect(find.byType(ConverterScreen), findsOneWidget);
    expect(find.text('Filters'), findsNothing);
    expect(find.byIcon(Icons.tune_rounded), findsNothing);
    expect(find.textContaining('Showing '), findsNothing);

    await tester.tap(find.text('Procedure').first);
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.text('Filters'), findsNothing);
    expect(find.textContaining('Showing '), findsNothing);
    expect(find.textContaining('CrPC → BNSS'), findsOneWidget);
    expect(find.textContaining('BNSS → CrPC'), findsOneWidget);
  });

  testWidgets('Hamburger menu has 4 items in order and opens searchable bilingual User Guide',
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

    await tester.tap(find.byIcon(Icons.menu_rounded));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    final aboutPos = tester.getTopLeft(find.text('About the Developer')).dy;
    final feedbackPos = tester.getTopLeft(find.text('Feedback & Suggestions')).dy;
    final guidePos = tester.getTopLeft(find.text('How to Use the App')).dy;
    final settingsPos = tester.getTopLeft(find.text('Settings')).dy;

    expect(aboutPos < feedbackPos, isTrue);
    expect(feedbackPos < guidePos, isTrue);
    expect(guidePos < settingsPos, isTrue);

    await tester.tap(find.text('How to Use the App'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.text('Guide Chapters'), findsOneWidget);
    expect(find.text('1. Getting Started & Navigation'), findsOneWidget);

    await tester.enterText(
      find.descendant(of: find.byType(UserGuideScreen), matching: find.byType(TextField)),
      'zamanat',
    );
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('3. Searching by Section & Keywords'), findsOneWidget);
  });

  testWidgets('Converter cards follow all 6 directions while non-directional mode stays new-law-first',
      (tester) async {
    Future<void> verifyDirection({
      required String srcAct,
      required String srcNum,
      required String dstAct,
      required String dstNum,
      required bool followDirection,
      required bool expectSrcOnLeft,
    }) async {
      final src = LegalSection(
        id: '${srcAct}_$srcNum',
        actCode: srcAct,
        sectionNumber: srcNum,
        sectionSortKey: srcNum.padLeft(4, '0'),
        sectionTitleEn: 'Source $srcNum',
        legalTextEn: 'Source body',
        amendmentVersion: '1.0',
        sourceUrl: 'https://example.org',
        verificationStatus: VerificationStatus.verified,
      );
      final dst = LegalSection(
        id: '${dstAct}_$dstNum',
        actCode: dstAct,
        sectionNumber: dstNum,
        sectionSortKey: dstNum.padLeft(4, '0'),
        sectionTitleEn: 'Dest $dstNum',
        legalTextEn: 'Dest body',
        amendmentVersion: '1.0',
        sourceUrl: 'https://example.org',
        verificationStatus: VerificationStatus.verified,
      );
      final corr = SectionCorrespondence(
        id: 'CORR_${srcAct}_$srcNum',
        sourceSectionId: src.id,
        targetSectionId: dst.id,
        sourceActCode: srcAct,
        targetActCode: dstAct,
        mappingType: MappingType.oneToOne,
        mappingExplanationEn: 'Test mapping',
        sourceEvidence: 'Test',
        reviewStatus: VerificationStatus.verified,
        sourceSection: src,
        targetSection: dst,
      );
      final item = SectionWithMappings(section: src, correspondences: [corr]);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SectionMappingCard(
              item: item,
              lang: AppLanguage.en,
              followDirection: followDirection,
              onTap: () {},
            ),
          ),
        ),
      );

      final srcX = tester.getTopLeft(find.text(src.localizedCode(AppLanguage.en))).dx;
      final dstX = tester.getTopLeft(find.text(dst.localizedCode(AppLanguage.en))).dx;
      expect(expectSrcOnLeft ? srcX < dstX : dstX < srcX, isTrue);
    }

    // 6 directional pairs: source always left, destination always right
    await verifyDirection(srcAct: 'IPC_1860', srcNum: '302', dstAct: 'BNS_2023', dstNum: '103', followDirection: true, expectSrcOnLeft: true);
    await verifyDirection(srcAct: 'BNS_2023', srcNum: '103', dstAct: 'IPC_1860', dstNum: '302', followDirection: true, expectSrcOnLeft: true);
    await verifyDirection(srcAct: 'CRPC_1973', srcNum: '154', dstAct: 'BNSS_2023', dstNum: '173', followDirection: true, expectSrcOnLeft: true);
    await verifyDirection(srcAct: 'BNSS_2023', srcNum: '173', dstAct: 'CRPC_1973', dstNum: '154', followDirection: true, expectSrcOnLeft: true);
    await verifyDirection(srcAct: 'IEA_1872', srcNum: '45', dstAct: 'BSA_2023', dstNum: '39', followDirection: true, expectSrcOnLeft: true);
    await verifyDirection(srcAct: 'BSA_2023', srcNum: '39', dstAct: 'IEA_1872', dstNum: '45', followDirection: true, expectSrcOnLeft: true);

    // Non-directional mode preserves new-law-first (BNS left of IPC)
    await verifyDirection(srcAct: 'IPC_1860', srcNum: '302', dstAct: 'BNS_2023', dstNum: '103', followDirection: false, expectSrcOnLeft: false);
  });
}

