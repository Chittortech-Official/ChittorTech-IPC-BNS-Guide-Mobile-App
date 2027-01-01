import 'dart:io';
import 'package:chittortech_police_legal_assistant/core/l10n/app_strings.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_colors.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_theme.dart';
import 'package:chittortech_police_legal_assistant/core/theme/app_typography.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/models/section_correspondence.dart';
import 'package:chittortech_police_legal_assistant/data/providers/app_providers.dart';
import 'package:chittortech_police_legal_assistant/features/comparison/notable_changes_screen.dart';
import 'package:chittortech_police_legal_assistant/features/converter/converter_screen.dart';
import 'package:chittortech_police_legal_assistant/features/home/home_screen.dart';
import 'package:chittortech_police_legal_assistant/shared/widgets/app_shell_scaffold.dart';
import 'package:chittortech_police_legal_assistant/shared/widgets/premium_ui_components.dart';
import 'package:chittortech_police_legal_assistant/shared/widgets/status_badges.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('chittortech_phase2b_');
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

  testWidgets('Search Legal Provisions button renders unclipped at 1.0 and 1.3 text scale',
      (tester) async {
    for (final scale in [1.0, 1.3]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languageProvider.overrideWith((ref) => AppLanguage.en),
            notableChangesProvider.overrideWith((ref) async => const []),
          ],
          child: MaterialApp(
            theme: AppTheme.light(isHindi: false),
            home: MediaQuery(
              data: MediaQueryData(
                size: const Size(360, 800),
                textScaler: TextScaler.linear(scale),
              ),
              child: const HomeScreen(),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 500)));
      await tester.pump();

      final labelFinder = find.text('Search Legal Provisions');
      expect(labelFinder, findsOneWidget);

      final buttonFinder = find.ancestor(
        of: labelFinder,
        matching: find.bySubtype<ButtonStyleButton>(),
      );
      expect(buttonFinder, findsOneWidget);

      final buttonBox = tester.getSize(buttonFinder);
      final labelBox = tester.getSize(labelFinder);
      expect(buttonBox.height, greaterThanOrEqualTo(48.0));
      // Available vertical clearance inside 10dp+10dp padding must exceed Manrope's glyph box.
      expect(buttonBox.height - 20.0, greaterThanOrEqualTo(labelBox.height));

      final theme = Theme.of(tester.element(labelFinder));
      expect(theme.textTheme.labelLarge?.fontFamily, AppTypography.englishUiFont);
      expect(theme.textTheme.labelLarge?.height, greaterThanOrEqualTo(1.38));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('Hindi search CTA renders unclipped in NotoSansDevanagari without italics',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith((ref) => AppLanguage.hi),
          notableChangesProvider.overrideWith((ref) async => const []),
        ],
        child: MaterialApp(
          theme: AppTheme.light(isHindi: true),
          home: const MediaQuery(
            data: MediaQueryData(
              size: Size(360, 800),
              textScaler: TextScaler.linear(1.2),
            ),
            child: HomeScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump();

    final hiLabel = find.text('विधिक धाराएँ खोजें');
    expect(hiLabel, findsOneWidget);
    final buttonFinder = find.ancestor(
      of: hiLabel,
      matching: find.bySubtype<ButtonStyleButton>(),
    );
    expect(tester.getSize(buttonFinder).height, greaterThanOrEqualTo(48.0));

    final theme = Theme.of(tester.element(hiLabel));
    expect(theme.textTheme.labelLarge?.fontFamily, AppTypography.hindiUiFont);
    expect(theme.textTheme.labelLarge?.fontStyle, FontStyle.normal);
    expect(tester.takeException(), isNull);
  });

  testWidgets('LanguageSwitcherAction renders हिंदी / Eng cleanly on standard and narrow screens',
      (tester) async {
    for (final width in [412.0, 320.0]) {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            languageProvider.overrideWith((ref) => AppLanguage.en),
            notableChangesProvider.overrideWith((ref) async => const []),
          ],
          child: MaterialApp(
            theme: AppTheme.light(isHindi: false),
            home: MediaQuery(
              data: MediaQueryData(size: Size(width, 800)),
              child: Scaffold(
                appBar: AppBar(
                  title: const Text('Incident Search'),
                  actions: const [LanguageSwitcherAction()],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
      if (width >= 360) {
        expect(find.textContaining('हिंदी / Eng', findRichText: true), findsOneWidget);
      } else {
        expect(find.text('हिंदी'), findsOneWidget);
      }
    }
  });

  testWidgets('MappingBadge and SegmentedControlBar use Phase 2A/2B heritage tokens',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light(isHindi: false),
          home: Scaffold(
            body: Column(
              children: [
                const MappingBadge(type: MappingType.partial, lang: AppLanguage.en),
                const MappingBadge(type: MappingType.newProvision, lang: AppLanguage.en),
                SegmentedControlBar<int>(
                  options: const [
                    FilterOption(value: 0, label: 'One'),
                    FilterOption(value: 1, label: 'Two'),
                  ],
                  selected: 0,
                  onSelected: (_) {},
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final partialText = tester.widget<Text>(find.text('Partial Mapping'));
    expect(partialText.style?.color, AppColors.terracotta);
    final newText = tester.widget<Text>(find.text('New Provision'));
    expect(newText.style?.color, AppColors.forestGreen);
    final activeSegText = tester.widget<Text>(find.text('One'));
    expect(activeSegText.style?.color, AppColors.forestGreen);
  });

  testWidgets('LegalDomainSelector is absent from Changes screen and present in Converter screen',
      (tester) async {
    Future<void> waitForLoad() async {
      for (var i = 0; i < 30; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
        await tester.pump();
        if (find.byType(CircularProgressIndicator).evaluate().isEmpty) {
          break;
        }
      }
      await tester.pump(const Duration(milliseconds: 300));
    }

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith((ref) => AppLanguage.en),
        ],
        child: MaterialApp(
          theme: AppTheme.light(isHindi: false),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(412, 800)),
            child: NotableChangesScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await waitForLoad();

    expect(find.byType(LegalDomainSelector), findsNothing);
    expect(find.byType(SingleRowFilterBar<MappingType?>), findsOneWidget);
    expect(find.text('Procedure'), findsNothing);
    expect(find.text('Evidence'), findsNothing);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          languageProvider.overrideWith((ref) => AppLanguage.en),
        ],
        child: MaterialApp(
          theme: AppTheme.light(isHindi: false),
          home: const MediaQuery(
            data: MediaQueryData(size: Size(412, 800)),
            child: ConverterScreen(),
          ),
        ),
      ),
    );
    await tester.pump();
    await waitForLoad();

    expect(find.byType(LegalDomainSelector), findsOneWidget);
    expect(find.text('Offences'), findsOneWidget);
    expect(find.text('Procedure'), findsOneWidget);
    expect(find.text('Evidence'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

