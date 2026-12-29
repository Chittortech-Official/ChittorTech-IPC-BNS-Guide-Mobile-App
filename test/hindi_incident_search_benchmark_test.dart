import 'dart:convert';
import 'dart:io';
import 'package:chittortech_police_legal_assistant/core/l10n/app_strings.dart';
import 'package:chittortech_police_legal_assistant/core/utils/incident_contextual_ranker.dart';
import 'package:chittortech_police_legal_assistant/data/local/database_helper.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/incident_search_repository.dart';
import 'package:chittortech_police_legal_assistant/data/repositories/legal_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

String _csvEscape(String v) {
  final clean = v.replaceAll('\r', ' ').replaceAll('\n', ' ');
  if (clean.contains(',') || clean.contains('"')) {
    return '"${clean.replaceAll('"', '""')}"';
  }
  return clean;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  test('Hindi Incident Finder 530-Case Accuracy Benchmark',
      timeout: const Timeout(Duration(minutes: 5)), () async {
    const phase = String.fromEnvironment('BENCHMARK_PHASE', defaultValue: 'final');
    final isBaseline = phase == 'baseline';

    final raw = await File(
      'docs/hindi-localization/incident_search_benchmark/HINDI_INCIDENT_SEARCH_TEST_CASES_500.json',
    ).readAsString();
    final root = jsonDecode(raw) as Map<String, dynamic>;
    final cases = (root['cases'] as List<dynamic>).cast<Map<String, dynamic>>();

    final tempDir = await Directory.systemTemp.createTemp('ct_hi_bench_');
    final legalDbPath = '${tempDir.path}/legal.db';
    final userDbPath = '${tempDir.path}/user.db';
    await File('assets/db/chittortech_legal_staging_preview.db').copy(legalDbPath);

    final legalDb = await openDatabase(legalDbPath, readOnly: true);
    final userDb = await openDatabase(
      userDbPath,
      version: 2,
      onCreate: (db, _) => DatabaseHelper.createUserLocalSchema(db),
    );
    await DatabaseHelper.instance.initializeForTesting(
      legalDatabase: legalDb,
      userDatabase: userDb,
      legalDbPath: legalDbPath,
    );

    final legalRepo = LegalRepository(legalDb: legalDb);
    final incidentRepo = IncidentSearchRepository(legalRepo);
    if (!isBaseline) {
      incidentRepo.resetCacheForTesting();
    }

    var posNonAmbig = 0;
    var top1Ok = 0;
    var top3Ok = 0;
    var top5Ok = 0;
    var multiCases = 0;
    var multiHitSum = 0.0;
    var ambigCases = 0;
    var ambigOk = 0;
    var abstCases = 0;
    var abstOk = 0;
    var totalResultsChecked = 0;
    var hiLocalizedOk = 0;
    var crashes = 0;
    var holdoutPos = 0;
    var holdoutTop3 = 0;
    var holdoutTop5 = 0;

    final outRows = <List<String>>[
      [
        'test_id',
        'query',
        'category',
        'normalized_query',
        'expected_provisions',
        'actual_top1',
        'actual_top3',
        'actual_top5',
        'missing_expected',
        'incorrect_or_irrelevant',
        'clarifications',
        'response_language',
        'execution_time_ms',
        'status',
        'failure_reason',
        'is_holdout',
      ]
    ];
    final failedRows = <List<String>>[outRows.first];

    for (final c in cases) {
      final id = c['id'] as String;
      final q = c['query'] as String;
      final cat = c['category'] as String;
      final expected = (c['expected_provisions'] as List<dynamic>).cast<String>();
      final expectAbst = c['expect_abstention'] as bool;
      final isAmbig = c['is_ambiguous'] as bool;
      final isHoldout = c['is_holdout'] as bool;
      final normQ = IncidentSearchRepository.normalize(q);

      final sw = Stopwatch()..start();
      var crashed = false;
      late GroupedIncidentSearchResult res;
      try {
        res = await incidentRepo.searchIncidentsGrouped(q);
      } catch (e) {
        crashed = true;
        crashes++;
        res = const GroupedIncidentSearchResult(
          mostRelevant: [],
          related: [],
          procedural: [],
          evidence: [],
          clarifications: [],
          fuzzyCorrections: [],
        );
      }
      sw.stop();

      final ranked = [
        ...res.mostRelevant,
        ...res.related,
        ...res.procedural,
        ...res.evidence,
      ];
      final actualKeys =
          ranked.map((e) => '${e.section.actCode}:${e.section.sectionNumber}').toList();

      // Check Hindi localization of returned sections
      for (final item in ranked.take(5)) {
        totalResultsChecked++;
        final s = item.section;
        if (s.localizedTitle(AppLanguage.hi).trim().isNotEmpty &&
            s.localizedText(AppLanguage.hi).trim().isNotEmpty &&
            s.localizedActName(AppLanguage.hi).trim().isNotEmpty) {
          hiLocalizedOk++;
        }
      }

      // Compute match sets by base section number too (e.g. BNS 103 covers 103_1/103_2 equivalence only on exact IDs)
      final expSet = expected
          .map((e) => e
              .replaceAll('BNS_2023:103_2', 'BNS_2023:103(2)')
              .replaceAll('BNS_2023:3_5', 'BNS_2023:3(5)'))
          .toSet();
      final top1 = actualKeys.take(1).toList();
      final top3 = actualKeys.take(3).toList();
      final top5 = actualKeys.take(5).toList();
      final top10 = actualKeys.take(10).toList();
      final matched5 = top5.where(expSet.contains).toList();
      final matched10 = top10.where(expSet.contains).toList();
      final missing = expSet.where((e) => !top5.contains(e)).toList();

      String status = 'PASS';
      String reason = '';
      var irrelevant = <String>[];

      if (crashed) {
        status = 'FAIL';
        reason = 'Search exception thrown';
      } else if (expectAbst) {
        abstCases++;
        if (actualKeys.isEmpty) {
          abstOk++;
          status = 'PASS';
        } else {
          status = 'FAIL';
          irrelevant = top5;
          reason = 'Expected empty abstention; returned ${top5.join("|")}';
        }
      } else if (isAmbig) {
        ambigCases++;
        // Ambiguous must either provide clarifications or candidate provisions covering at least one expected provision without crashing
        if (res.clarifications.isNotEmpty || top5.any(expSet.contains)) {
          ambigOk++;
          status = res.clarifications.isNotEmpty ? 'PASS' : 'PARTIAL';
          if (status == 'PARTIAL') reason = 'Candidate provisions returned without clarification prompts';
        } else {
          status = 'FAIL';
          reason = 'Neither clarifications nor candidate expected provision found';
        }
      } else {
        posNonAmbig++;
        final h1 = top1.isNotEmpty && expSet.contains(top1.first);
        final h3 = top3.any(expSet.contains);
        final h5 = top5.any(expSet.contains);
        if (h1) top1Ok++;
        if (h3) top3Ok++;
        if (h5) top5Ok++;
        if (isHoldout) {
          holdoutPos++;
          if (h3) holdoutTop3++;
          if (h5) holdoutTop5++;
        }

        if (cat == 'multiple_offence') {
          multiCases++;
          // Check how many expected acts/sections are represented (pair IPC/BNS equivalents or hit count >= 2)
          final matchedBnsOrIpc = expSet.where(top10.contains).length;
          // Normalize expected count by unique concepts (~half since each has BNS + IPC)
          final approxDistinctConcepts = (expSet.length / 2).ceil().clamp(2, 4);
          final rec = (matched10.length / approxDistinctConcepts).clamp(0.0, 1.0);
          multiHitSum += rec;
          if (!h5) {
            status = 'FAIL';
            reason = 'Top-5 missed all expected multiple offences (${top5.join("|")})';
          } else if (matchedBnsOrIpc < 2) {
            status = 'PARTIAL';
            reason = 'Only matched 1 provision across multiple offences';
          }
        } else {
          if (h1) {
            status = 'PASS';
          } else if (h5) {
            status = 'PARTIAL';
            reason = 'Matched in Top-5 (${matched5.join("|")}) but missed Top-1 (${top1.join("|")})';
          } else {
            status = 'FAIL';
            reason = 'Missed Top-5; actual Top-5=${top5.join("|")}';
          }
        }
      }

      final row = <String>[
        id,
        q,
        cat,
        normQ,
        expected.join('|'),
        top1.isEmpty ? '' : top1.first,
        top3.join('|'),
        top5.join('|'),
        missing.join('|'),
        irrelevant.join('|'),
        res.clarifications.join('|'),
        ranked.isEmpty ? 'hi(empty)' : 'hi',
        sw.elapsedMilliseconds.toString(),
        status,
        reason,
        isHoldout.toString(),
      ];
      outRows.add(row);
      if (status != 'PASS') failedRows.add(row);
    }

    final targetCsv = isBaseline
        ? 'docs/hindi-localization/incident_search_benchmark/HINDI_INCIDENT_SEARCH_BASELINE_RESULTS.csv'
        : 'docs/hindi-localization/incident_search_benchmark/HINDI_INCIDENT_SEARCH_FINAL_RESULTS.csv';
    await File(targetCsv).writeAsString(
      outRows.map((r) => r.map(_csvEscape).join(',')).join('\n'),
    );
    if (!isBaseline) {
      await File('docs/hindi-localization/incident_search_benchmark/HINDI_INCIDENT_SEARCH_FAILED_CASES.csv')
          .writeAsString(failedRows.map((r) => r.map(_csvEscape).join(',')).join('\n'));
    }

    final top1Pct = posNonAmbig > 0 ? (top1Ok / posNonAmbig) * 100 : 0.0;
    final top3Pct = posNonAmbig > 0 ? (top3Ok / posNonAmbig) * 100 : 0.0;
    final top5Pct = posNonAmbig > 0 ? (top5Ok / posNonAmbig) * 100 : 0.0;
    final multiPct = multiCases > 0 ? (multiHitSum / multiCases) * 100 : 0.0;
    final abstPct = abstCases > 0 ? (abstOk / abstCases) * 100 : 0.0;
    final ambigPct = ambigCases > 0 ? (ambigOk / ambigCases) * 100 : 0.0;
    final locPct = totalResultsChecked > 0 ? (hiLocalizedOk / totalResultsChecked) * 100 : 100.0;
    final holdoutT3 = holdoutPos > 0 ? (holdoutTop3 / holdoutPos) * 100 : 0.0;
    final holdoutT5 = holdoutPos > 0 ? (holdoutTop5 / holdoutPos) * 100 : 0.0;

    final summary = {
      'phase': phase,
      'total_cases': cases.length,
      'positive_non_ambiguous': posNonAmbig,
      'top1_ok': top1Ok,
      'top3_ok': top3Ok,
      'top5_ok': top5Ok,
      'top1_pct': double.parse(top1Pct.toStringAsFixed(2)),
      'top3_pct': double.parse(top3Pct.toStringAsFixed(2)),
      'top5_pct': double.parse(top5Pct.toStringAsFixed(2)),
      'multi_cases': multiCases,
      'multi_recall_pct': double.parse(multiPct.toStringAsFixed(2)),
      'ambig_cases': ambigCases,
      'ambig_ok_pct': double.parse(ambigPct.toStringAsFixed(2)),
      'abst_cases': abstCases,
      'abst_ok': abstOk,
      'abst_pct': double.parse(abstPct.toStringAsFixed(2)),
      'hi_localized_ok': hiLocalizedOk,
      'hi_localized_total': totalResultsChecked,
      'hi_localization_pct': double.parse(locPct.toStringAsFixed(2)),
      'holdout_pos': holdoutPos,
      'holdout_top3_pct': double.parse(holdoutT3.toStringAsFixed(2)),
      'holdout_top5_pct': double.parse(holdoutT5.toStringAsFixed(2)),
      'crashes': crashes,
      'non_pass_rows': failedRows.length - 1,
    };
    await File('docs/hindi-localization/incident_search_benchmark/benchmark_metrics_$phase.json')
        .writeAsString(const JsonEncoder.withIndent('  ').convert(summary));
    print('BENCHMARK_SUMMARY($phase): ${jsonEncode(summary)}');

    await DatabaseHelper.instance.close();
    await tempDir.delete(recursive: true);

    expect(crashes, 0);
    expect(locPct, equals(100.0));
    if (!isBaseline) {
      expect(top1Pct, greaterThanOrEqualTo(90.0));
      expect(top3Pct, greaterThanOrEqualTo(97.0));
      expect(top5Pct, greaterThanOrEqualTo(98.0));
      expect(multiPct, greaterThanOrEqualTo(90.0));
      expect(abstPct, greaterThanOrEqualTo(95.0));
    }
  });
}

