import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart';

void main() async {
  final dbFile = File('assets/db/chittortech_legal_staging_preview.db');
  final sha = sha256.convert(await dbFile.readAsBytes()).toString().toUpperCase();
  print('Bundled Staging Asset: ${dbFile.path} | size=${await dbFile.length()} | sha256=$sha');

  final db = sqlite3.open(dbFile.path, mode: OpenMode.readOnly);

  print('\n=== 1. SPECIFIC REPRODUCTION: CRPC 44 & BNSS 41 ===');
  for (final id in ['CRPC_1973_44', 'BNSS_2023_41']) {
    final rows = db.select('''
      SELECT id, act_code, section_number, section_title_en, section_title_hi,
             legal_text_en, legal_text_hi, short_explanation_hi, hindi_verification_status
      FROM legal_sections WHERE id = ?
    ''', [id]);
    if (rows.isEmpty) {
      print('$id: NOT FOUND');
      continue;
    }
    final r = rows.first;
    final enText = (r['legal_text_en'] as String? ?? '');
    final hiText = (r['legal_text_hi'] as String? ?? '');
    final hiTitle = (r['section_title_hi'] as String? ?? '');
    final hiExp = (r['short_explanation_hi'] as String? ?? '');
    print('--- $id ---');
    print('hindi_verification_status: ${r['hindi_verification_status']}');
    print('title_en (${(r['section_title_en'] as String? ?? '').length}c): ${r['section_title_en']}');
    print('title_hi (${hiTitle.length}c): $hiTitle');
    print('legal_text_en (${enText.length}c): ${enText.replaceAll('\n', ' ').substring(0, enText.length > 220 ? 220 : enText.length)}');
    print('legal_text_hi (${hiText.length}c): ${hiText.replaceAll('\n', ' ')}');
    print('short_exp_hi (${hiExp.length}c): ${hiExp.replaceAll('\n', ' ')}');
  }

  print('\n=== 2. PER-ACT HINDI STATUTORY TEXT COVERAGE AUDIT (ALL 2,364 RECORDS) ===');
  final acts = ['IPC_1860', 'BNS_2023', 'CRPC_1973', 'BNSS_2023', 'IEA_1872', 'BSA_2023'];
  var grandTotal = 0, grandTitle = 0, grandSum = 0, grandComplete = 0, grandTitleOnly = 0, grandSummaryTrunc = 0, grandMissing = 0;

  for (final act in acts) {
    final rows = db.select('''
      SELECT id, section_number, section_title_hi, legal_text_en, legal_text_hi,
             short_explanation_hi, hindi_verification_status
      FROM legal_sections WHERE act_code = ?
    ''', [act]);

    int total = rows.length;
    int hasTitleHi = 0, hasSumHi = 0;
    int missingHi = 0, titleOnly = 0, summaryOrTruncated = 0, complete = 0;
    final statusCounts = <String, int>{};

    for (final r in rows) {
      final st = (r['hindi_verification_status'] as String?) ?? 'null';
      statusCounts[st] = (statusCounts[st] ?? 0) + 1;

      final tHi = (r['section_title_hi'] as String? ?? '').trim();
      final sHi = (r['short_explanation_hi'] as String? ?? '').trim();
      final en = (r['legal_text_en'] as String? ?? '').trim();
      final hi = (r['legal_text_hi'] as String? ?? '').trim();

      if (tHi.isNotEmpty) hasTitleHi++;
      if (sHi.isNotEmpty) hasSumHi++;

      if (hi.isEmpty ||
          st == 'source_unavailable' ||
          hi.startsWith('आधिकारिक हिंदी वैधानिक पाठ उपलब्ध नहीं')) {
        missingHi++;
        continue;
      }

      // Normalize to compare title vs body
      final normHi = hi.replaceFirst(RegExp(r'^\d+[A-Za-zक-ह]*[.\s—–-]*'), '').trim();
      final normTitle = tHi.replaceFirst(RegExp(r'^\d+[A-Za-zक-ह]*[.\s—–-]*'), '').trim();

      if (normTitle.isNotEmpty &&
          (normHi == normTitle || hi == tHi || (hi.length <= tHi.length + 18 && en.length > hi.length * 2))) {
        titleOnly++;
      } else if (en.length > 220 && hi.length < (en.length * 0.40)) {
        summaryOrTruncated++;
      } else {
        complete++;
      }
    }

    grandTotal += total;
    grandTitle += hasTitleHi;
    grandSum += hasSumHi;
    grandComplete += complete;
    grandTitleOnly += titleOnly;
    grandSummaryTrunc += summaryOrTruncated;
    grandMissing += missingHi;

    print('$act: total=$total | title_hi=$hasTitleHi | short_exp_hi=$hasSumHi | '
        'COMPLETE=$complete | TITLE_ONLY=$titleOnly | SUMMARY_OR_TRUNCATED=$summaryOrTruncated | MISSING=$missingHi | '
        'statuses=$statusCounts');
  }

  print('TOTAL: total=$grandTotal | title_hi=$grandTitle | short_exp_hi=$grandSum | '
      'COMPLETE=$grandComplete | TITLE_ONLY=$grandTitleOnly | SUMMARY_OR_TRUNCATED=$grandSummaryTrunc | MISSING=$grandMissing');

  db.dispose();
}

