import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart';

bool isCleanDevanagari(String text) {
  if (text.trim().isEmpty) return false;
  final broken = RegExp(r'(ि्|कायर्|वषर्|जुमार्|व्यकि्त|अहिहियम|हवस्तार|कििाएगा|प्रवति|एतसि्म|पर्ेरित|पर्वंचित|अथार्त्|सम्पूणर्|पर्वतर्न)');
  if (broken.hasMatch(text)) return false;
  final deva = RegExp(r'[\u0900-\u097F]').allMatches(text).length;
  final latin = RegExp(r'[A-Za-z]').allMatches(text).length;
  final total = deva + latin;
  if (deva < 3 || total == 0) return false;
  return (deva / total) >= 0.85;
}

Future<void> main() async {
  final root = Directory.current.path;
  final phaseAJsonFile = File('$root/tools/legal_pipeline/staging/legal_dataset_phase_a.json');
  final schemaFile = File('$root/tools/legal_pipeline/sqlite_schema_staging.sql');
  final outDbFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_phase_a_staging.db');
  final batchDir = Directory('$root/tools/legal_pipeline/staging/ai_hindi_batches');

  final data = jsonDecode(await phaseAJsonFile.readAsString()) as Map<String, dynamic>;
  final sources = (data['sources'] as List).cast<Map<String, dynamic>>();
  final sections = (data['sections'] as List).cast<Map<String, dynamic>>();
  final subsections = (data['subsections'] as List).cast<Map<String, dynamic>>();
  final correspondences = (data['correspondences'] as List).cast<Map<String, dynamic>>();
  final comparisons = (data['comparisons'] as List).cast<Map<String, dynamic>>();
  final categories = (data['incident_categories'] as List).cast<Map<String, dynamic>>();
  final catRefs = (data['incident_section_references'] as List).cast<Map<String, dynamic>>();

  final aiById = <String, Map<String, dynamic>>{};
  for (var i = 1; i <= 10; i++) {
    final bNum = i.toString().padLeft(2, '0');
    final f = File('${batchDir.path}/batch_${bNum}_out.json');
    if (!await f.exists()) continue;
    final list = (jsonDecode(await f.readAsString()) as List).cast<Map<String, dynamic>>();
    for (final item in list) {
      aiById[item['id'] as String] = item;
    }
  }

  int aiAccepted = 0;
  int aiRejected = 0;
  for (final s in sections) {
    final curStatus = s['hindi_verification_status'] as String? ?? 'source_unavailable';
    if (curStatus != 'source_unavailable') continue;

    final ai = aiById[s['id']];
    if (ai == null) continue;

    final tHi = (ai['section_title_hi'] as String? ?? '').trim();
    final bodyHi = (ai['legal_text_hi'] as String? ?? '').trim();

    if (isCleanDevanagari(tHi) && isCleanDevanagari(bodyHi)) {
      s['section_title_hi'] = tHi;
      s['legal_text_hi'] = bodyHi;
      s['hindi_verification_status'] = 'unofficial_ai_translation_needs_review';
      aiAccepted++;
    } else {
      aiRejected++;
    }
  }

  // Update Hindi summaries in legal_comparisons with newly populated Hindi section titles
  final secById = <String, Map<String, dynamic>>{for (final s in sections) s['id'] as String: s};
  final corrById = <String, Map<String, dynamic>>{for (final c in correspondences) c['id'] as String: c};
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
  }

  data['dataset_version'] = '2026.12.18-phaseA-hindi-complete-v4';
  await phaseAJsonFile.writeAsString(const JsonEncoder.withIndent('  ').convert(data));

  final schemaSql = await schemaFile.readAsString();
  if (await outDbFile.exists()) await outDbFile.delete();
  final db = sqlite3.open(outDbFile.path);
  try {
    db.execute(schemaSql);
    db.execute('BEGIN TRANSACTION;');

    final metaStmt = db.prepare('INSERT INTO dataset_meta (meta_key, meta_value) VALUES (?, ?)');
    metaStmt.execute(['dataset_version', '2026.12.18-phaseA-hindi-complete-v4']);
    metaStmt.execute(['schema_version', data['schema_version'].toString()]);
    metaStmt.execute(['last_verified_at', '2026-12-18']);
    metaStmt.close();

    final srcStmt = db.prepare(
      'INSERT INTO legal_sources (id, source_name, source_type, url, document_reference, published_date, retrieved_at, notes) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final s in sources) {
      srcStmt.execute([
        s['id'], s['source_name'] ?? s['document_title'] ?? s['authority_name'] ?? s['id'],
        s['source_type'] ?? s['authority_name'] ?? 'official_government',
        s['url'] ?? s['source_url'], s['document_reference'] ?? s['document_identifier'],
        s['published_date'] ?? s['publication_date'], s['retrieved_at'], s['notes'],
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
        a['act_code'], a['act_name_en'], a['act_name_hi'], shortName, shortNameHi,
        enactYear, a['effective_date'], isRepealed, a['source_id'],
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
        c['id'], c['source_section_id'] ?? c['ipc_section_id'],
        c['target_section_id'] ?? c['bns_section_id'],
        c['source_act_code'] ?? 'IPC_1860', c['target_act_code'] ?? 'BNS_2023',
        c['mapping_type'] ?? 'one_to_one',
        (c['mapping_explanation_en'] ?? c['mapping_summary_en'] ?? '').toString(),
        c['mapping_explanation_hi'] ?? c['mapping_summary_hi'],
        c['source_evidence'], c['source_id'] ?? 'SRC_NCRB_SANKALAN',
        c['review_status'] ?? c['verification_status'] ?? 'needs_review',
        c['mapping_confidence'] ?? 'source_table_only',
        c['source_text_verification_status'] ?? 'pending_clause_check',
        c['clause_comparison_status'] ?? 'pending_clause_review',
        c['procedural_verification_status'] ?? 'pending_bnss_check',
        c['source_cross_check_status'] ?? 'pending_clause_check',
        autoStatus, c['verification_notes'],
        c['human_approval_status'] ?? 'pending_human_review', c['last_verified_at'],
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

    db.execute('COMMIT;');

    final integrity = db.select('PRAGMA integrity_check;').first.values.first;
    final fkViolations = db.select('PRAGMA foreign_key_check;');
    db.execute("INSERT INTO legal_sections_fts(legal_sections_fts) VALUES('integrity-check');");
    final ftsMurderHi = db.select("SELECT COUNT(*) FROM legal_sections_fts WHERE legal_sections_fts MATCH 'हत्या';").first.values.first;
    final ftsTheftHi = db.select("SELECT COUNT(*) FROM legal_sections_fts WHERE legal_sections_fts MATCH 'चोरी';").first.values.first;

    final statusCounts = db.select(
      'SELECT hindi_verification_status, COUNT(*) c FROM legal_sections GROUP BY hindi_verification_status ORDER BY c DESC;',
    );

    db.execute('ANALYZE;');
    db.execute('VACUUM;');

    final bytes = await outDbFile.readAsBytes();
    final sha = sha256.convert(bytes).toString().toUpperCase();

    stdout.writeln('=== FINAL PHASE A HINDI INTEGRATION & VALIDATION ===');
    stdout.writeln('AI batches merged: ${aiById.length} | accepted=$aiAccepted | rejected=$aiRejected');
    for (final row in statusCounts) {
      stdout.writeln('  hindi_verification_status=${row['hindi_verification_status']}: ${row['c']}');
    }
    stdout.writeln('DB size: ${bytes.length} bytes | SHA-256: $sha');
    stdout.writeln('PRAGMA integrity_check: $integrity | FK violations: ${fkViolations.length}');
    stdout.writeln('FTS5("हत्या"): $ftsMurderHi | FTS5("चोरी"): $ftsTheftHi');
  } finally {
    db.close();
  }
}

