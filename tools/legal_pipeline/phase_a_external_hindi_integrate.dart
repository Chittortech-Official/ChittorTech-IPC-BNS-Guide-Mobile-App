import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart';

/// Strict Unicode Devanagari & broken-font-mapping validator for Hindi candidates.
({bool passed, double devaRatio, String reason, String cleaned}) validateHindiCandidate(
  String raw, {
  bool isTitle = false,
}) {
  var text = raw
      .replaceAll(RegExp(r'\r\n?'), '\n')
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();

  if (text.isEmpty || (!isTitle && text.length < 20)) {
    return (passed: false, devaRatio: 0.0, reason: 'too_short', cleaned: text);
  }

  final devaMatches = RegExp(r'[\u0900-\u097F]').allMatches(text).length;
  final latinMatches = RegExp(r'[A-Za-z]').allMatches(text).length;
  final totalLetters = devaMatches + latinMatches;
  final ratio = totalLetters == 0 ? 0.0 : devaMatches / totalLetters;
  final strayLatin = RegExp(r'\b(?!IPC\b|BNS\b|BNSS\b|BSA\b)[A-Za-z]{2,}\b').allMatches(text).length;

  // Detect actual broken legacy-font normalization artifacts (matra-halant or trailing misordered repha)
  final brokenFontPatterns = RegExp(
    r'(ि्|कायर्|वषर्|जुमार्|व्यकि्त|अहिहियम|हवस्तार|कििाएगा|प्रवति|एतसि्म|पर्ेरित|पर्वंचित|अथार्त्|सम्पूणर्|पर्वतर्न)',
  );
  final hasBrokenFont = brokenFontPatterns.hasMatch(text);

  if (hasBrokenFont) {
    return (
      passed: false,
      devaRatio: ratio,
      reason: 'broken_legacy_font_mapping',
      cleaned: text,
    );
  }

  if (devaMatches < (isTitle ? 3 : 20) || ratio < 0.94 || strayLatin > 0) {
    return (
      passed: false,
      devaRatio: ratio,
      reason: 'low_devanagari_purity (deva=$devaMatches, latin=$latinMatches, stray=$strayLatin)',
      cleaned: text,
    );
  }

  return (passed: true, devaRatio: ratio, reason: 'ok', cleaned: text);
}

Future<void> main() async {
  final root = Directory.current.path;
  final phaseAJsonFile = File('$root/tools/legal_pipeline/staging/legal_dataset_phase_a.json');
  final bnsCandFile = File('$root/tools/legal_pipeline/staging/BNS_2023_HINDI_CANDIDATES.json');
  final ipcCandFile = File('$root/tools/legal_pipeline/staging/IPC_1860_HINDI_RECOVERY_CANDIDATES.json');
  final manifestFile = File('$root/tools/legal_pipeline/staging/CHITTORTECH_HINDI_SOURCE_MANIFEST.json');
  final schemaFile = File('$root/tools/legal_pipeline/sqlite_schema_staging.sql');
  final outDbFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_phase_a_staging.db');
  final outReportFile = File('$root/tools/legal_pipeline/staging/external_hindi_validation_report.json');

  final data = jsonDecode(await phaseAJsonFile.readAsString()) as Map<String, dynamic>;
  final bnsCandJson = jsonDecode(await bnsCandFile.readAsString()) as Map<String, dynamic>;
  final ipcCandJson = jsonDecode(await ipcCandFile.readAsString()) as Map<String, dynamic>;
  final manifestJson = jsonDecode(await manifestFile.readAsString()) as Map<String, dynamic>;

  final sources = (data['sources'] as List).cast<Map<String, dynamic>>();
  final sections = (data['sections'] as List).cast<Map<String, dynamic>>();
  final subsections = (data['subsections'] as List).cast<Map<String, dynamic>>();
  final correspondences = (data['correspondences'] as List).cast<Map<String, dynamic>>();
  final comparisons = (data['comparisons'] as List).cast<Map<String, dynamic>>();
  final categories = (data['incident_categories'] as List).cast<Map<String, dynamic>>();
  final catRefs = (data['incident_section_references'] as List).cast<Map<String, dynamic>>();

  // Register external Hindi reference source in legal_sources
  if (!sources.any((s) => s['id'] == 'BNS_HI_REFERENCE')) {
    final bnsRef = (manifestJson['sources'] as Map<String, dynamic>)['BNS_HI_REFERENCE'] as Map<String, dynamic>;
    sources.add({
      'id': 'BNS_HI_REFERENCE',
      'source_name': 'BNS 2023 Hindi Secondary Reference Transcription (Staging Only)',
      'source_type': 'secondary_reference',
      'url': bnsRef['url'],
      'document_reference': 'Law Maker BNS 2023 Hindi PDF (SHA-256: ${bnsRef['sha256']})',
      'published_date': '2024-07-01',
      'retrieved_at': '2026-12-18',
      'notes': bnsRef['description'],
    });
  }

  final bnsCandByNum = <String, Map<String, dynamic>>{
    for (final r in (bnsCandJson['records'] as List).cast<Map<String, dynamic>>())
      r['section_number'].toString(): r,
  };
  final ipcCandByNum = <String, Map<String, dynamic>>{
    for (final r in (ipcCandJson['records'] as List).cast<Map<String, dynamic>>())
      r['section_number'].toString(): r,
  };

  int beforeOfficialOcrHi = sections.where((s) => s['hindi_verification_status'] == 'ocr_extracted_needs_review').length;

  int bnsPromoted = 0;
  int bnsKeptOfficialOcr = 0;
  int bnsRejected = 0;
  int bnsTitlesAdded = 0;

  int ipcPromoted = 0;
  int ipcKeptOfficialOcr = 0;
  int ipcRejected = 0;
  int ipcTitlesAdded = 0;

  final candidateRows = <Map<String, dynamic>>[];
  final unresolvedRecords = <Map<String, dynamic>>[];

  for (final s in sections) {
    final act = s['act_code'] as String;
    final numStr = s['section_number'] as String;
    final curStatus = s['hindi_verification_status'] as String? ?? 'source_unavailable';

    if (act == 'BNS_2023') {
      // Handle compatibility IDs by stripping _2 etc. or matching parent
      final lookupNum = numStr.contains('(') ? numStr.split('(').first : numStr;
      final cand = bnsCandByNum[lookupNum];
      if (cand == null) {
        unresolvedRecords.add({'id': s['id'], 'act_code': act, 'section_number': numStr, 'reason': 'no_external_candidate'});
        continue;
      }

      final titleVal = validateHindiCandidate((cand['candidate_title_hi'] as String?) ?? '', isTitle: true);
      final textVal = validateHindiCandidate((cand['candidate_text_hi'] as String?) ?? '', isTitle: false);

      candidateRows.add({
        'section_id': s['id'],
        'act_code': act,
        'section_number': numStr,
        'source_id': cand['source_id'],
        'candidate_title_hi': titleVal.cleaned,
        'candidate_text_hi': textVal.cleaned,
        'validation_status': (titleVal.passed && textVal.passed) ? 'passed_quality_gate' : 'rejected',
        'validation_reason': textVal.passed ? 'ok' : textVal.reason,
      });

      if (titleVal.passed) {
        s['section_title_hi'] = titleVal.cleaned;
        bnsTitlesAdded++;
      }

      if (curStatus == 'ocr_extracted_needs_review') {
        // Keep official BPR&D OCR text where it already passed strict 96% gate
        bnsKeptOfficialOcr++;
      } else if (textVal.passed) {
        s['legal_text_hi'] = textVal.cleaned;
        s['hindi_verification_status'] = 'secondary_reference_needs_review';
        bnsPromoted++;
      } else {
        bnsRejected++;
        unresolvedRecords.add({'id': s['id'], 'act_code': act, 'section_number': numStr, 'reason': textVal.reason});
      }
    } else if (act == 'IPC_1860') {
      final cand = ipcCandByNum[numStr];
      if (cand == null) {
        if (curStatus != 'ocr_extracted_needs_review') {
          unresolvedRecords.add({'id': s['id'], 'act_code': act, 'section_number': numStr, 'reason': 'no_external_candidate'});
        } else {
          ipcKeptOfficialOcr++;
        }
        continue;
      }

      final rawText = (cand['candidate_text_hi'] as String?) ?? '';
      final textVal = validateHindiCandidate(rawText, isTitle: false);

      // Extract potential title from "123. Title—Body" if clean
      String? candTitle;
      final titleMatch = RegExp(r'^\[?\d+[A-Zक-ह]*\.\s*([^—\-\n]+)').firstMatch(rawText.trim());
      if (titleMatch != null) {
        final tv = validateHindiCandidate(titleMatch.group(1)!, isTitle: true);
        if (tv.passed) candTitle = tv.cleaned;
      }

      candidateRows.add({
        'section_id': s['id'],
        'act_code': act,
        'section_number': numStr,
        'source_id': 'IPC_HI_GOV_OLDER',
        'candidate_title_hi': candTitle ?? '',
        'candidate_text_hi': textVal.cleaned,
        'validation_status': textVal.passed ? 'passed_quality_gate' : 'rejected_quarantined',
        'validation_reason': textVal.reason,
      });

      if (candTitle != null) {
        s['section_title_hi'] = candTitle;
        ipcTitlesAdded++;
      }

      if (curStatus == 'ocr_extracted_needs_review') {
        ipcKeptOfficialOcr++;
      } else if (textVal.passed) {
        s['legal_text_hi'] = textVal.cleaned;
        s['hindi_verification_status'] = 'secondary_reference_needs_review';
        ipcPromoted++;
      } else {
        ipcRejected++;
        unresolvedRecords.add({'id': s['id'], 'act_code': act, 'section_number': numStr, 'reason': textVal.reason});
      }
    }
  }

  // Re-populate Hindi comparison summaries with newly added Hindi section titles!
  final secById = <String, Map<String, dynamic>>{for (final s in sections) s['id'] as String: s};
  final corrById = <String, Map<String, dynamic>>{for (final c in correspondences) c['id'] as String: c};
  int compHiUpdated = 0;
  for (final cmp in comparisons) {
    final corr = corrById[cmp['correspondence_id']];
    if (corr == null) continue;
    final srcId = (corr['source_section_id'] ?? corr['ipc_section_id']) as String?;
    final tgtId = (corr['target_section_id'] ?? corr['bns_section_id']) as String?;
    final src = srcId != null ? secById[srcId] : null;
    final tgt = tgtId != null ? secById[tgtId] : null;
    final mType = (corr['mapping_type'] as String? ?? 'one_to_one');

    final bnsNum = tgt?['section_number'] ?? '—';
    final ipcNum = src?['section_number'] ?? '—';
    final bnsTitleHi = (tgt?['section_title_hi'] as String?)?.trim();
    final ipcTitleHi = (src?['section_title_hi'] as String?)?.trim();
    final bnsTitle = (bnsTitleHi != null && bnsTitleHi.isNotEmpty) ? bnsTitleHi : (tgt?['section_title_en'] ?? '');
    final ipcTitle = (ipcTitleHi != null && ipcTitleHi.isNotEmpty) ? ipcTitleHi : (src?['section_title_en'] ?? '');

    if (mType == 'new_provision') {
      cmp['previous_provision_summary_hi'] = 'IPC 1860 में कोई सीधा समकक्ष प्रावधान नहीं।';
      cmp['new_provision_summary_hi'] = 'BNS धारा $bnsNum: $bnsTitle';
    } else if (mType == 'repealed_or_omitted') {
      cmp['previous_provision_summary_hi'] = 'IPC धारा $ipcNum: $ipcTitle';
      cmp['new_provision_summary_hi'] = 'BNS 2023 में लोप / कोई सीधा समकक्ष नहीं।';
    } else {
      cmp['previous_provision_summary_hi'] = 'IPC धारा $ipcNum: $ipcTitle';
      cmp['new_provision_summary_hi'] = 'BNS धारा $bnsNum: $bnsTitle';
    }
    compHiUpdated++;
  }

  await phaseAJsonFile.writeAsString(const JsonEncoder.withIndent('  ').convert(data));

  // Build staging SQLite DB including `hindi_recovery_candidates` staging table
  final schemaSql = await schemaFile.readAsString();
  if (await outDbFile.exists()) await outDbFile.delete();
  final db = sqlite3.open(outDbFile.path);
  try {
    db.execute(schemaSql);
    db.execute('''
      CREATE TABLE IF NOT EXISTS hindi_recovery_candidates (
        section_id TEXT PRIMARY KEY,
        act_code TEXT NOT NULL,
        section_number TEXT NOT NULL,
        source_id TEXT,
        candidate_title_hi TEXT,
        candidate_text_hi TEXT,
        validation_status TEXT NOT NULL,
        validation_reason TEXT
      );
    ''');
    db.execute('BEGIN TRANSACTION;');

    final metaStmt = db.prepare('INSERT INTO dataset_meta (meta_key, meta_value) VALUES (?, ?)');
    metaStmt.execute(['dataset_version', '2026.12.18-phaseA-hindi-staging-v3']);
    metaStmt.execute(['schema_version', data['schema_version'].toString()]);
    metaStmt.execute(['last_verified_at', '2026-12-18']);
    metaStmt.close();

    final srcStmt = db.prepare(
      'INSERT INTO legal_sources (id, source_name, source_type, url, document_reference, published_date, retrieved_at, notes) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final s in sources) {
      srcStmt.execute([
        s['id'],
        s['source_name'] ?? s['document_title'] ?? s['authority_name'] ?? s['id'],
        s['source_type'] ?? s['authority_name'] ?? 'official_government',
        s['url'] ?? s['source_url'],
        s['document_reference'] ?? s['document_identifier'],
        s['published_date'] ?? s['publication_date'],
        s['retrieved_at'],
        s['notes'],
      ]);
    }
    srcStmt.close();

    final actStmt = db.prepare(
      'INSERT INTO legal_acts (act_code, act_name_en, act_name_hi, short_name_en, short_name_hi, enactment_year, effective_date, is_repealed, source_id) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final a in (data['acts'] as List).cast<Map<String, dynamic>>()) {
      final shortName = a['short_name_en'] ?? a['short_name'] ?? a['act_code'];
      final shortNameHi = a['short_name_hi'] ?? (shortName == 'IPC' ? 'आईपीसी' : 'बीएनएस');
      final enactYear = a['enactment_year'] ??
          int.tryParse((a['enactment_date'] as String? ?? '').split('-').first) ??
          (a['act_code'] == 'IPC_1860' ? 1860 : 2023);
      final isRepealed = a['is_repealed'] ?? (a['repealed_by_act_code'] != null ? 1 : 0);
      actStmt.execute([
        a['act_code'],
        a['act_name_en'],
        a['act_name_hi'],
        shortName,
        shortNameHi,
        enactYear,
        a['effective_date'],
        isRepealed,
        a['source_id'],
      ]);
    }
    actStmt.close();

    final secStmt = db.prepare(
      'INSERT INTO legal_sections ('
      'id, act_code, section_number, section_sort_key, chapter_number, chapter_title_en, chapter_title_hi, '
      'section_title_en, section_title_hi, legal_text_en, legal_text_hi, short_explanation_en, short_explanation_hi, '
      'keywords_en, keywords_hi, effective_date, source_id, source_url, source_document_id, verification_status, '
      'english_verification_status, hindi_verification_status, mapping_verification_status, human_review_status, '
      'repeal_status, gap_classification, amendment_act, effective_from, effective_to, verification_notes, '
      'punishment_summary, cognizable, bailable, triable_by, last_verified_at'
      ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final s in sections) {
      secStmt.execute([
        s['id'], s['act_code'], s['section_number'], s['section_sort_key'], s['chapter_number'],
        s['chapter_title_en'], s['chapter_title_hi'], s['section_title_en'], s['section_title_hi'],
        s['legal_text_en'], s['legal_text_hi'], s['short_explanation_en'], s['short_explanation_hi'],
        s['keywords_en'], s['keywords_hi'], s['effective_date'], s['source_id'], s['source_url'],
        s['source_document_id'], s['verification_status'], s['english_verification_status'],
        s['hindi_verification_status'], s['mapping_verification_status'],
        s['human_review_status'] ?? 'pending_human_review', s['repeal_status'] ?? 'active',
        s['gap_classification'], s['amendment_act'], s['effective_from'], s['effective_to'],
        s['verification_notes'], s['punishment_summary'], s['cognizable'], s['bailable'],
        s['triable_by'], s['last_verified_at'],
      ]);
    }
    secStmt.close();

    final subStmt = db.prepare(
      'INSERT INTO legal_subsections (id, section_id, act_code, section_number, subsection_label, subsection_text_en) '
      'VALUES (?, ?, ?, ?, ?, ?)',
    );
    for (final sub in subsections) {
      subStmt.execute([
        sub['id'], sub['section_id'], sub['act_code'], sub['section_number'],
        sub['subsection_label'], sub['subsection_text_en'],
      ]);
    }
    subStmt.close();

    final excludedCorrIds = <String>{};
    final corrStmt = db.prepare(
      'INSERT INTO section_correspondences ('
      'id, source_section_id, target_section_id, source_act_code, target_act_code, mapping_type, '
      'mapping_explanation_en, mapping_explanation_hi, source_evidence, source_id, review_status, '
      'mapping_confidence, source_text_verification_status, clause_comparison_status, procedural_verification_status, '
      'source_cross_check_status, automated_verification_status, verification_notes, human_approval_status, last_verified_at'
      ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final c in correspondences) {
      final autoStatus = (c['automated_verification_status'] ?? 'source_insufficient').toString();
      if (autoStatus == 'incorrect_mapping') {
        excludedCorrIds.add(c['id'] as String);
        continue;
      }
      corrStmt.execute([
        c['id'],
        c['source_section_id'] ?? c['ipc_section_id'],
        c['target_section_id'] ?? c['bns_section_id'],
        c['source_act_code'] ?? 'IPC_1860',
        c['target_act_code'] ?? 'BNS_2023',
        c['mapping_type'] ?? 'one_to_one',
        (c['mapping_explanation_en'] ?? c['mapping_summary_en'] ?? '').toString(),
        c['mapping_explanation_hi'] ?? c['mapping_summary_hi'],
        c['source_evidence'],
        c['source_id'] ?? 'SRC_NCRB_SANKALAN',
        c['review_status'] ?? c['verification_status'] ?? 'needs_review',
        c['mapping_confidence'] ?? 'source_table_only',
        c['source_text_verification_status'] ?? 'pending_clause_check',
        c['clause_comparison_status'] ?? 'pending_clause_review',
        c['procedural_verification_status'] ?? 'pending_bnss_check',
        c['source_cross_check_status'] ?? 'pending_clause_check',
        autoStatus,
        c['verification_notes'],
        c['human_approval_status'] ?? 'pending_human_review',
        c['last_verified_at'],
      ]);
    }
    corrStmt.close();

    if (data['amendment_history'] != null) {
      final amdStmt = db.prepare(
        'INSERT INTO amendment_history ('
        'id, act_code, amending_act_title, amending_act_number, enactment_date, commencement_date, '
        'affected_sections, change_type, summary_en, source_citation, verification_status'
        ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      );
      for (final a in (data['amendment_history'] as List).cast<Map<String, dynamic>>()) {
        amdStmt.execute([
          a['id'], a['act_code'], a['amending_act_title'], a['amending_act_number'],
          a['enactment_date'], a['commencement_date'], a['affected_sections'],
          a['change_type'], a['summary_en'], a['source_citation'], a['verification_status'],
        ]);
      }
      amdStmt.close();
    }

    final cmpStmt = db.prepare(
      'INSERT INTO legal_comparisons ('
      'id, correspondence_id, previous_provision_summary_en, previous_provision_summary_hi, '
      'new_provision_summary_en, new_provision_summary_hi, wording_changes_en, punishment_changes_en, '
      'important_exceptions_en, scope_changes_en, completeness_status, verification_status, source_id, last_verified_at'
      ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final cmp in comparisons) {
      if (excludedCorrIds.contains(cmp['correspondence_id'])) continue;
      cmpStmt.execute([
        cmp['id'], cmp['correspondence_id'],
        cmp['previous_provision_summary_en'] ?? '', cmp['previous_provision_summary_hi'],
        cmp['new_provision_summary_en'] ?? '', cmp['new_provision_summary_hi'],
        cmp['wording_changes_en'], cmp['punishment_changes_en'],
        cmp['important_exceptions_en'], cmp['scope_changes_en'],
        cmp['completeness_status'], cmp['verification_status'] ?? 'pending_verification',
        cmp['source_id'] ?? 'SRC_NCRB_SANKALAN', cmp['last_verified_at'],
      ]);
    }
    cmpStmt.close();

    final catStmt = db.prepare(
      'INSERT INTO incident_categories ('
      'id, slug, title_en, title_hi, plain_description_en, plain_description_hi, '
      'key_elements_to_review_en, key_elements_to_review_hi, important_cautions_en, important_cautions_hi, '
      'display_order, verification_status, last_verified_at'
      ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final cat in categories) {
      catStmt.execute([
        cat['id'], cat['slug'], cat['title_en'], cat['title_hi'],
        cat['plain_description_en'] ?? '', cat['plain_description_hi'] ?? '',
        cat['key_elements_to_review_en'], cat['key_elements_to_review_hi'],
        cat['important_cautions_en'], cat['important_cautions_hi'],
        cat['display_order'] ?? 0, cat['verification_status'], cat['last_verified_at'],
      ]);
    }
    catStmt.close();

    final refStmt = db.prepare(
      'INSERT INTO incident_section_references ('
      'id, incident_id, section_id, relevance_note_en, relevance_note_hi, is_primary, display_order'
      ') VALUES (?, ?, ?, ?, ?, ?, ?)',
    );
    for (final ref in catRefs) {
      refStmt.execute([
        ref['id'], ref['incident_id'] ?? ref['category_id'], ref['section_id'],
        ref['relevance_note_en'], ref['relevance_note_hi'],
        ref['is_primary'] ?? 0, ref['display_order'] ?? 0,
      ]);
    }
    refStmt.close();

    final candStmt = db.prepare(
      'INSERT INTO hindi_recovery_candidates ('
      'section_id, act_code, section_number, source_id, candidate_title_hi, candidate_text_hi, validation_status, validation_reason'
      ') VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final cr in candidateRows) {
      candStmt.execute([
        cr['section_id'], cr['act_code'], cr['section_number'], cr['source_id'],
        cr['candidate_title_hi'], cr['candidate_text_hi'], cr['validation_status'], cr['validation_reason'],
      ]);
    }
    candStmt.close();

    db.execute('COMMIT;');

    final integrity = db.select('PRAGMA integrity_check;').first.values.first;
    final fkViolations = db.select('PRAGMA foreign_key_check;');
    db.execute("INSERT INTO legal_sections_fts(legal_sections_fts) VALUES('integrity-check');");
    final ftsHi = db.select("SELECT COUNT(*) FROM legal_sections_fts WHERE legal_sections_fts MATCH 'हत्या';").first.values.first;
    db.execute('ANALYZE;');
    db.execute('VACUUM;');

    final bytes = await outDbFile.readAsBytes();
    final sha = sha256.convert(bytes).toString().toUpperCase();

    final summary = {
      'before_ocr_hi_count': beforeOfficialOcrHi,
      'bns_kept_official_ocr': bnsKeptOfficialOcr,
      'bns_promoted_secondary_ref': bnsPromoted,
      'bns_rejected': bnsRejected,
      'bns_titles_hi_added': bnsTitlesAdded,
      'ipc_kept_official_ocr': ipcKeptOfficialOcr,
      'ipc_promoted_secondary_ref': ipcPromoted,
      'ipc_rejected': ipcRejected,
      'ipc_titles_hi_added': ipcTitlesAdded,
      'total_hindi_text_sections': bnsKeptOfficialOcr + bnsPromoted + ipcKeptOfficialOcr + ipcPromoted,
      'total_hindi_comparisons': compHiUpdated,
      'candidate_staging_rows': candidateRows.length,
      'unresolved_count': unresolvedRecords.length,
      'db_bytes': bytes.length,
      'db_sha256': sha,
      'fts_hindi_hatya_matches': ftsHi,
      'unresolved_sample': unresolvedRecords.take(50).toList(),
    };
    await outReportFile.writeAsString(const JsonEncoder.withIndent('  ').convert(summary));

    stdout.writeln('=== EXTERNAL HINDI INTEGRATION SUMMARY ===');
    stdout.writeln('BNS_2023: official_ocr=$bnsKeptOfficialOcr, promoted_secondary=$bnsPromoted, rejected=$bnsRejected, titles_hi=$bnsTitlesAdded');
    stdout.writeln('IPC_1860: official_ocr=$ipcKeptOfficialOcr, promoted_secondary=$ipcPromoted, rejected=$ipcRejected, titles_hi=$ipcTitlesAdded');
    stdout.writeln('Total sections with Hindi text: ${summary['total_hindi_text_sections']} / ${sections.length}');
    stdout.writeln('Hindi comparisons updated: $compHiUpdated / ${comparisons.length}');
    stdout.writeln('DB size: ${bytes.length} bytes | SHA-256: $sha');
    stdout.writeln('PRAGMA integrity_check: $integrity | FK violations: ${fkViolations.length} | FTS5("हत्या"): $ftsHi');
  } finally {
    db.close();
  }
}
