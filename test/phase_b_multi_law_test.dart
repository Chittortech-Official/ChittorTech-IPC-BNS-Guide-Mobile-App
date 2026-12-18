import 'dart:io';
import 'package:chittortech_police_legal_assistant/app.dart';
import 'package:chittortech_police_legal_assistant/core/constants/legal_domain.dart';
import 'package:chittortech_police_legal_assistant/core/l10n/app_strings.dart';
import 'package:chittortech_police_legal_assistant/core/utils/date_formatter.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/legal_repository.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/preferences_repository.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/situation_repository.dart';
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
    tempDir = await Directory.systemTemp.createTemp('chittortech_phase_b_');
    final legalDbPath = '${tempDir.path}/legal_phase_b.db';
    final userDbPath = '${tempDir.path}/user.db';
    await File('tools/legal_pipeline/staging/chittortech_legal_phase_b_staging.db')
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

  test('LegalDomain config and DateFormatter DD/MM/YYYY invariants', () {
    expect(LegalDomain.offences.oldActCode, 'IPC_1860');
    expect(LegalDomain.offences.newActCode, 'BNS_2023');
    expect(LegalDomain.procedure.oldActCode, 'CRPC_1973');
    expect(LegalDomain.procedure.newActCode, 'BNSS_2023');
    expect(LegalDomain.evidence.oldActCode, 'IEA_1872');
    expect(LegalDomain.evidence.newActCode, 'BSA_2023');

    expect(LegalDomain.isNewActCode('BNS_2023'), isTrue);
    expect(LegalDomain.isNewActCode('BNSS_2023'), isTrue);
    expect(LegalDomain.isNewActCode('BSA_2023'), isTrue);
    expect(LegalDomain.isOldActCode('IPC_1860'), isTrue);
    expect(LegalDomain.isOldActCode('CRPC_1973'), isTrue);
    expect(LegalDomain.isOldActCode('IEA_1872'), isTrue);

    expect(DateFormatter.formatDisplayDate('2024-07-01'), '01/07/2024');
    expect(DateFormatter.formatDisplayDate('2026-12-18'), '18/12/2026');
    expect(DateFormatter.formatDisplayDate('January 5, 2027'), '05/01/2027');
  });

  test('PreferencesRepository persists selected LegalDomain', () async {
    final prefs = PreferencesRepository(userDb: userDb);
    expect(await prefs.getLawDomain(), LegalDomain.offences);

    await prefs.setLawDomain(LegalDomain.procedure);
    expect(await prefs.getLawDomain(), LegalDomain.procedure);

    await prefs.setLawDomain(LegalDomain.evidence);
    expect(await prefs.getLawDomain(), LegalDomain.evidence);

    await prefs.setLawDomain(LegalDomain.offences);
    expect(await prefs.getLawDomain(), LegalDomain.offences);
  });

  test('LegalRepository and SituationRepository isolate domains without leakage', () async {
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
    expect(procChanges, isEmpty);
    expect(evChanges, isEmpty);

    final offSits = await sitRepo.searchSituations('', domain: LegalDomain.offences);
    final procSits = await sitRepo.searchSituations('', domain: LegalDomain.procedure);
    final evSits = await sitRepo.searchSituations('', domain: LegalDomain.evidence);

    expect(offSits.length, 6);
    expect(procSits, isEmpty);
    expect(evSits, isEmpty);
  });

  testWidgets('Global LegalDomainSelector switches domains and shows honest unavailable state',
      (tester) async {
    Future<void> pumpUntilReady() async {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await tester.pumpWidget(
      const ProviderScope(child: ChittorTechLegalApp()),
    );
    await pumpUntilReady();

    // Default domain: Offences (IPC / BNS)
    expect(find.text('IPC / BNS Converter'), findsOneWidget);
    expect(find.text('Procedure'), findsOneWidget);
    expect(find.text('Evidence'), findsOneWidget);

    // Switch to Procedure (CrPC <-> BNSS)
    await tester.tap(find.text('Procedure'));
    await pumpUntilReady();

    expect(find.text('CrPC / BNSS Converter'), findsOneWidget);
    expect(find.text('CrPC → BNSS'), findsOneWidget);
    expect(find.text('BNSS → CrPC'), findsOneWidget);
    expect(find.text(AppStrings.get(AppLanguage.en, 'domainDatasetPendingTitle')), findsOneWidget);

    // Switch to Evidence (IEA <-> BSA)
    await tester.tap(find.text('Evidence'));
    await pumpUntilReady();

    expect(find.text('IEA / BSA Converter'), findsOneWidget);
    expect(find.text('IEA → BSA'), findsOneWidget);
    expect(find.text('BSA → IEA'), findsOneWidget);

    // Switch back to Offences so persisted preference returns to default
    await tester.tap(find.text('Offences'));
    await pumpUntilReady();
  });
}
