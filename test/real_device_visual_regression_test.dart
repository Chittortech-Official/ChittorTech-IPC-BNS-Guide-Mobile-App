import 'dart:io';
import 'package:chittortech_police_legal_assistant/core/constants/app_constants.dart';
import 'package:chittortech_police_legal_assistant/core/l10n/app_strings.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_theme.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/models/legal_section.dart';
import 'package:chittortech_police_legal_assistant/data/models/section_correspondence.dart';
import 'package:chittortech_police_legal_assistant/features/comparison/comparison_screen.dart';
import 'package:chittortech_police_legal_assistant/features/converter/converter_screen.dart';
import 'package:chittortech_police_legal_assistant/features/converter/section_detail_screen.dart';
import 'package:chittortech_police_legal_assistant/features/situation_finder/situation_finder_screen.dart';
import 'package:chittortech_police_legal_assistant/features/splash/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('chittortech_vis_reg_');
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

  testWidgets('BUG 1: SplashScreen renders official logo with BoxFit.contain and no ClipOval',
      (tester) async {
    tester.view.physicalSize = const Size(360, 804);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: SplashScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pump(const Duration(milliseconds: 50));

    final logoFinder = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is AssetImage &&
          (w.image as AssetImage).assetName == AppConstants.officialLogoAsset,
    );
    expect(logoFinder, findsOneWidget);
    final logoImage = tester.widget<Image>(logoFinder);
    expect(logoImage.fit, BoxFit.contain);
    expect(find.ancestor(of: logoFinder, matching: find.byType(ClipOval)), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final size in const [
    Size(320, 568),
    Size(360, 640),
    Size(393, 873),
    Size(412, 915),
  ]) {
    for (final scale in const [1.0, 1.3, 1.5, 2.0]) {
      testWidgets(
        'BUG 2: SituationFinderScreen renders real cards without overflow at ${size.width.toInt()}x${size.height.toInt()} @ ${scale}x (EN)',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);

          await tester.pumpWidget(
            ProviderScope(
              child: MaterialApp(
                theme: AppTheme.light(),
                home: MediaQuery(
                  data: MediaQueryData(
                    size: size,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: const SituationFinderScreen(),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
          await tester.pump(const Duration(milliseconds: 350));

          expect(find.text('Potentially Relevant Provisions'), findsWidgets);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  for (final size in const [
    Size(320, 568),
    Size(360, 640),
    Size(393, 873),
    Size(412, 915),
  ]) {
    for (final scale in const [1.0, 1.3, 1.5, 2.0]) {
      testWidgets(
        'BUG 3: ConverterScreen in Hindi renders cleanly without overflow at ${size.width.toInt()}x${size.height.toInt()} @ ${scale}x',
        (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                languageProvider.overrideWith((ref) => AppLanguage.hi),
              ],
              child: MaterialApp(
                theme: AppTheme.light(),
                home: MediaQuery(
                  data: MediaQueryData(
                    size: size,
                    textScaler: TextScaler.linear(scale),
                  ),
                  child: const ConverterScreen(),
                ),
              ),
            ),
          );
          await tester.pump();
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 120)));
          await tester.pump(const Duration(milliseconds: 350));

          expect(find.text('IPC / BNS परिवर्तक'), findsOneWidget);
          expect(find.text(AppStrings.get(AppLanguage.hi, 'hindiTextUnavailableNotice')), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  }

  testWidgets('BUG 3: ComparisonScreen & SectionDetailScreen in Hindi use localized UI strings',
      (tester) async {
    tester.view.physicalSize = const Size(360, 804);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // Verify AppStrings Hindi does not mix English in comparisonPendingMessage
    expect(
      AppStrings.get(AppLanguage.hi, 'comparisonPendingMessage'),
      equals('तुलना सत्यापन लंबित है।'),
    );

    const dummyCorr = SectionCorrespondence(
      id: 'corr_test_1',
      sourceSectionId: 'ipc_302',
      targetSectionId: 'bns_103_1',
      sourceActCode: 'IPC_1860',
      targetActCode: 'BNS_2023',
      mappingType: MappingType.oneToOne,
      mappingExplanationEn: 'Test correspondence',
      sourceEvidence: 'NCRB Sankalan',
      reviewStatus: VerificationStatus.needsReview,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith((ref) => AppLanguage.hi),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const ComparisonScreen(correspondence: dummyCorr),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('वास्तव में क्या बदला?'), findsOneWidget);
    expect(find.text('कोई सीधा IPC समतुल्य नहीं'), findsOneWidget);
    expect(find.text('विलोपित / कोई सीधा BNS समतुल्य नहीं'), findsOneWidget);
    expect(find.text(AppStrings.get(AppLanguage.hi, 'hindiTextUnavailableNotice')), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith((ref) => AppLanguage.hi),
        ],
        child: MaterialApp(
          theme: AppTheme.light(),
          home: const SectionDetailScreen(sectionId: 'bns_103_1'),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.textContaining('धारा'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}

