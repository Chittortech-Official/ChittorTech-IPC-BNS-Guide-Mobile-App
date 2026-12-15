import 'dart:convert';
import 'dart:io';
import 'package:sqlite3/sqlite3.dart';

Future<void> main() async {
  final root = Directory.current.path;
  final jsonFile = File('$root/tools/legal_pipeline/staging/legal_dataset_full.json');
  final schemaFile = File('$root/tools/legal_pipeline/sqlite_schema_staging.sql');
  final outDbFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_full_staging.db');
  final outGzFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_full_staging.db.gz');

  if (!await jsonFile.exists() || !await schemaFile.exists()) {
    stderr.writeln('ERROR: Missing legal_dataset_full.json or sqlite_schema_staging.sql');
    exit(1);
  }

  final data = jsonDecode(await jsonFile.readAsString()) as Map<String, dynamic>;
  final schemaSql = await schemaFile.readAsString();

  if (await outDbFile.exists()) await outDbFile.delete();
  if (await outGzFile.exists()) await outGzFile.delete();

  final db = sqlite3.open(outDbFile.path);
  try {
    db.execute(schemaSql);

    db.execute('BEGIN TRANSACTION;');
    // dataset_meta
    final metaStmt = db.prepare('INSERT INTO dataset_meta (meta_key, meta_value) VALUES (?, ?)');
    metaStmt.execute(['dataset_version', data['dataset_version'].toString()]);
    metaStmt.execute(['schema_version', data['schema_version'].toString()]);
    metaStmt.execute(['last_verified_at', data['last_verified_at'].toString()]);
    metaStmt.close();

    // sources
    final srcStmt = db.prepare(
      'INSERT INTO legal_sources (id, source_name, source_type, url, document_reference, published_date, retrieved_at, notes) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final s in (data['sources'] as List).cast<Map<String, dynamic>>()) {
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

    // acts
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

    // sections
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
    for (final s in (data['sections'] as List).cast<Map<String, dynamic>>()) {
      secStmt.execute([
        s['id'],
        s['act_code'],
        s['section_number'],
        s['section_sort_key'],
        s['chapter_number'],
        s['chapter_title_en'],
        s['chapter_title_hi'],
        s['section_title_en'],
        s['section_title_hi'],
        s['legal_text_en'],
        s['legal_text_hi'],
        s['short_explanation_en'],
        s['short_explanation_hi'],
        s['keywords_en'],
        s['keywords_hi'],
        s['effective_date'],
        s['source_id'],
        s['source_url'],
        s['source_document_id'],
        s['verification_status'],
        s['english_verification_status'],
        s['hindi_verification_status'],
        s['mapping_verification_status'],
        s['human_review_status'] ?? 'pending_human_review',
        s['repeal_status'] ?? 'active',
        s['gap_classification'],
        s['amendment_act'],
        s['effective_from'],
        s['effective_to'],
        s['verification_notes'],
        s['punishment_summary'],
        s['cognizable'],
        s['bailable'],
        s['triable_by'],
        s['last_verified_at'],
      ]);
    }
    secStmt.close();

    // subsections
    final subStmt = db.prepare(
      'INSERT INTO legal_subsections (id, section_id, act_code, section_number, subsection_label, subsection_text_en) '
      'VALUES (?, ?, ?, ?, ?, ?)',
    );
    for (final sub in (data['subsections'] as List).cast<Map<String, dynamic>>()) {
      subStmt.execute([
        sub['id'],
        sub['section_id'],
        sub['act_code'],
        sub['section_number'],
        sub['subsection_label'],
        sub['subsection_text_en'],
      ]);
    }
    subStmt.close();

    // correspondences
    final corrStmt = db.prepare(
      'INSERT INTO section_correspondences ('
      'id, source_section_id, target_section_id, source_act_code, target_act_code, mapping_type, '
      'mapping_explanation_en, mapping_explanation_hi, source_evidence, source_id, review_status, '
      'mapping_confidence, source_text_verification_status, clause_comparison_status, procedural_verification_status, '
      'source_cross_check_status, automated_verification_status, verification_notes, human_approval_status, last_verified_at'
      ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final c in (data['correspondences'] as List).cast<Map<String, dynamic>>()) {
      corrStmt.execute([
        c['id'],
        c['source_section_id'] ?? c['ipc_section_id'],
        c['target_section_id'] ?? c['bns_section_id'],
        c['source_act_code'] ?? 'IPC_1860',
        c['target_act_code'] ?? 'BNS_2023',
        c['mapping_type'] ?? 'one_to_one',
        c['mapping_explanation_en'] ?? c['mapping_summary_en'] ?? '',
        c['mapping_explanation_hi'] ?? c['mapping_summary_hi'],
        c['source_evidence'],
        c['source_id'] ?? 'SRC_NCRB_SANKALAN',
        c['review_status'] ?? c['verification_status'] ?? 'needs_review',
        c['mapping_confidence'] ?? 'source_table_only',
        c['source_text_verification_status'] ?? 'pending_clause_check',
        c['clause_comparison_status'] ?? 'pending_clause_review',
        c['procedural_verification_status'] ?? 'pending_bnss_check',
        c['source_cross_check_status'] ?? 'pending_clause_check',
        c['automated_verification_status'] ?? 'source_insufficient',
        c['verification_notes'],
        c['human_approval_status'] ?? 'pending_human_review',
        c['last_verified_at'],
      ]);
    }
    corrStmt.close();

    // amendment_history
    if (data['amendment_history'] != null) {
      final amdStmt = db.prepare(
        'INSERT INTO amendment_history ('
        'id, act_code, amending_act_title, amending_act_number, enactment_date, commencement_date, '
        'affected_sections, change_type, summary_en, source_citation, verification_status'
        ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
      );
      for (final a in (data['amendment_history'] as List).cast<Map<String, dynamic>>()) {
        amdStmt.execute([
          a['id'],
          a['act_code'],
          a['amending_act_title'],
          a['amending_act_number'],
          a['enactment_date'],
          a['commencement_date'],
          a['affected_sections'],
          a['change_type'],
          a['summary_en'],
          a['source_citation'],
          a['verification_status'],
        ]);
      }
      amdStmt.close();
    }

    // comparisons
    final cmpStmt = db.prepare(
      'INSERT INTO legal_comparisons ('
      'id, correspondence_id, previous_provision_summary_en, previous_provision_summary_hi, '
      'new_provision_summary_en, new_provision_summary_hi, wording_changes_en, punishment_changes_en, '
      'important_exceptions_en, scope_changes_en, completeness_status, verification_status, source_id, last_verified_at'
      ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final cmp in (data['comparisons'] as List).cast<Map<String, dynamic>>()) {
      cmpStmt.execute([
        cmp['id'],
        cmp['correspondence_id'],
        cmp['previous_provision_summary_en'] ?? cmp['old_provision_summary_en'] ?? '',
        cmp['previous_provision_summary_hi'] ?? cmp['old_provision_summary_hi'],
        cmp['new_provision_summary_en'] ?? '',
        cmp['new_provision_summary_hi'],
        cmp['wording_changes_en'],
        cmp['punishment_changes_en'] ?? cmp['penalty_change_en'],
        cmp['important_exceptions_en'],
        cmp['scope_changes_en'],
        cmp['completeness_status'],
        cmp['verification_status'] ?? 'pending_verification',
        cmp['source_id'] ?? 'SRC_NCRB_SANKALAN',
        cmp['last_verified_at'],
      ]);
    }
    cmpStmt.close();

    // incident_categories
    final catStmt = db.prepare(
      'INSERT INTO incident_categories ('
      'id, slug, title_en, title_hi, plain_description_en, plain_description_hi, '
      'key_elements_to_review_en, key_elements_to_review_hi, important_cautions_en, important_cautions_hi, '
      'display_order, verification_status, last_verified_at'
      ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    );
    for (final cat in (data['incident_categories'] as List).cast<Map<String, dynamic>>()) {
      catStmt.execute([
        cat['id'],
        cat['slug'],
        cat['title_en'],
        cat['title_hi'],
        cat['plain_description_en'] ?? cat['description_en'] ?? '',
        cat['plain_description_hi'] ?? cat['description_hi'] ?? '',
        cat['key_elements_to_review_en'],
        cat['key_elements_to_review_hi'],
        cat['important_cautions_en'],
        cat['important_cautions_hi'],
        cat['display_order'] ?? cat['sort_order'] ?? 0,
        cat['verification_status'],
        cat['last_verified_at'],
      ]);
    }
    catStmt.close();

    // incident_section_references
    final refStmt = db.prepare(
      'INSERT INTO incident_section_references ('
      'id, incident_id, section_id, relevance_note_en, relevance_note_hi, is_primary, display_order'
      ') VALUES (?, ?, ?, ?, ?, ?, ?)',
    );
    for (final ref in (data['incident_section_references'] as List).cast<Map<String, dynamic>>()) {
      refStmt.execute([
        ref['id'],
        ref['incident_id'] ?? ref['category_id'],
        ref['section_id'],
        ref['relevance_note_en'],
        ref['relevance_note_hi'],
        ref['is_primary'] ?? 0,
        ref['display_order'] ?? ref['sort_order'] ?? 0,
      ]);
    }
    refStmt.close();

    db.execute('COMMIT;');

    // Integrity and FK checks + FTS5 integrity-check (single pass, benchmarks skipped per Phase 4.2 instruction)
    final integrity = db.select('PRAGMA integrity_check;').first.values.first;
    final fkViolations = db.select('PRAGMA foreign_key_check;');
    db.execute("INSERT INTO legal_sections_fts(legal_sections_fts) VALUES('integrity-check');");
    stdout.writeln('PRAGMA integrity_check: $integrity');
    stdout.writeln('PRAGMA foreign_key_check rows: ${fkViolations.length}');
    stdout.writeln('FTS5 integrity-check: ok');
    if (integrity != 'ok' || fkViolations.isNotEmpty) {
      stderr.writeln('ERROR: Integrity or FK check failed!');
      exit(2);
    }

    db.execute('ANALYZE;');
    db.execute('VACUUM;');

    // Measure size with FTS5
    final dbBytesWithFts = await outDbFile.readAsBytes();
    final gzBytesWithFts = gzip.encode(dbBytesWithFts);
    await outGzFile.writeAsBytes(gzBytesWithFts);
    final jsonBytes = await jsonFile.readAsBytes();
    final jsonGzBytes = gzip.encode(jsonBytes);

    // Measure FTS5 overhead by dropping FTS5 in a temp copy
    final tmpNoFts = File('$root/tools/legal_pipeline/staging/tmp_nofts.db');
    if (await tmpNoFts.exists()) await tmpNoFts.delete();
    await outDbFile.copy(tmpNoFts.path);
    final dbNoFts = sqlite3.open(tmpNoFts.path);
    dbNoFts.execute('DROP TRIGGER legal_sections_ai; DROP TRIGGER legal_sections_ad; DROP TRIGGER legal_sections_au; DROP TABLE legal_sections_fts; VACUUM;');
    dbNoFts.close();
    final noFtsSize = await tmpNoFts.length();
    await tmpNoFts.delete();

    stdout.writeln('--- SIZE SUMMARY ---');
    stdout.writeln('legal_dataset_full.json: ${jsonBytes.length} bytes (${(jsonBytes.length / 1024).toStringAsFixed(2)} KB)');
    stdout.writeln('legal_dataset_full.json.gz: ${jsonGzBytes.length} bytes (${(jsonGzBytes.length / 1024).toStringAsFixed(2)} KB)');
    stdout.writeln('chittortech_legal_full_staging.db (with FTS5): ${dbBytesWithFts.length} bytes (${(dbBytesWithFts.length / 1024).toStringAsFixed(2)} KB)');
    stdout.writeln('chittortech_legal_full_staging.db.gz (with FTS5): ${gzBytesWithFts.length} bytes (${(gzBytesWithFts.length / 1024).toStringAsFixed(2)} KB)');
    stdout.writeln('SQLite DB without FTS5: $noFtsSize bytes (${(noFtsSize / 1024).toStringAsFixed(2)} KB)');
    stdout.writeln('FTS5 index overhead: ${dbBytesWithFts.length - noFtsSize} bytes (${((dbBytesWithFts.length - noFtsSize) / 1024).toStringAsFixed(2)} KB)');
  } finally {
    db.close();
  }
}
