import 'dart:convert';
import 'dart:io';

/// Legal Data Validation, SQLite Bundle Builder, and Supabase Seed Exporter.
/// Run with: dart run tools/legal_pipeline/validate_and_build.dart
Future<void> main() async {
  final root = Directory.current.path;
  final jsonFile = File('$root/tools/legal_pipeline/data/legal_dataset.json');
  final schemaFile = File('$root/tools/legal_pipeline/sqlite_schema.sql');
  final outDbFile = File('$root/assets/db/chittortech_legal.db');
  final outSeedFile = File('$root/supabase/seed/seed_legal_data.sql');
  final outReportFile = File('$root/docs/VERIFICATION_REPORT.md');

  if (!await jsonFile.exists() || !await schemaFile.exists()) {
    stderr.writeln('ERROR: Run from repository root. Missing legal_dataset.json or sqlite_schema.sql');
    exit(1);
  }

  final data = jsonDecode(await jsonFile.readAsString()) as Map<String, dynamic>;
  final errors = <String>[];
  final reviewQueue = <String>[];

  final sources = (data['sources'] as List).cast<Map<String, dynamic>>();
  final acts = (data['acts'] as List).cast<Map<String, dynamic>>();
  final sections = (data['sections'] as List).cast<Map<String, dynamic>>();
  final correspondences = (data['correspondences'] as List).cast<Map<String, dynamic>>();
  final comparisons = (data['comparisons'] as List).cast<Map<String, dynamic>>();
  final incidents = (data['incident_categories'] as List).cast<Map<String, dynamic>>();
  final incidentRefs = (data['incident_section_references'] as List).cast<Map<String, dynamic>>();

  // 1. Validate uniqueness & references
  final sourceIds = <String>{};
  for (final s in sources) {
    final id = s['id'] as String;
    if (!sourceIds.add(id)) errors.add('Duplicate source ID: $id');
  }

  final actCodes = <String>{};
  for (final a in acts) {
    final code = a['act_code'] as String;
    if (!actCodes.add(code)) errors.add('Duplicate act_code: $code');
  }

  final sectionIds = <String>{};
  final actSectionPairs = <String>{};
  for (final sec in sections) {
    final id = sec['id'] as String;
    final actCode = sec['act_code'] as String;
    final secNum = sec['section_number'] as String;
    final status = sec['verification_status'] as String;

    if (!sectionIds.add(id)) errors.add('Duplicate section ID: $id');
    if (!actCodes.contains(actCode)) errors.add('Unknown act_code $actCode on $id');
    if (!actSectionPairs.add('$actCode:$secNum')) {
      errors.add('Duplicate (act_code, section_number): $actCode $secNum');
    }
    if ((sec['source_url'] as String? ?? '').isEmpty) {
      errors.add('Missing source_url on $id');
    }
    if (status != 'verified') {
      reviewQueue.add('- **Section** `$id` ($actCode $secNum): `$status`');
    }
  }

  final corrIds = <String>{};
  for (final c in correspondences) {
    final id = c['id'] as String;
    if (!corrIds.add(id)) errors.add('Duplicate correspondence ID: $id');
    final src = c['source_section_id'] as String?;
    final tgt = c['target_section_id'] as String?;
    if (src != null && !sectionIds.contains(src)) {
      errors.add('Broken source_section_id $src in $id');
    }
    if (tgt != null && !sectionIds.contains(tgt)) {
      errors.add('Broken target_section_id $tgt in $id');
    }
    if (c['review_status'] != 'verified') {
      reviewQueue.add('- **Correspondence** `$id`: `${c['review_status']}`');
    }
  }

  for (final comp in comparisons) {
    final cid = comp['correspondence_id'] as String;
    if (!corrIds.contains(cid)) errors.add('Broken correspondence_id $cid in ${comp['id']}');
    if (comp['verification_status'] != 'verified') {
      reviewQueue.add('- **Comparison** `${comp['id']}`: `${comp['verification_status']}`');
    }
  }

  final incIds = {for (final i in incidents) i['id'] as String};
  for (final ref in incidentRefs) {
    if (!incIds.contains(ref['incident_id'])) {
      errors.add('Broken incident_id ${ref['incident_id']}');
    }
    if (!sectionIds.contains(ref['section_id'])) {
      errors.add('Broken section_id ${ref['section_id']} in incident ref ${ref['id']}');
    }
  }

  if (errors.isNotEmpty) {
    stderr.writeln('VALIDATION FAILED (${errors.length} errors):');
    for (final e in errors) {
      stderr.writeln('  - $e');
    }
    exit(1);
  }

  // 2. Build SQL INSERT statements
  final sqlBuf = StringBuffer();
  String q(Object? v) {
    if (v == null) return 'NULL';
    if (v is num) return v.toString();
    final s = v.toString().replaceAll("'", "''");
    return "'$s'";
  }

  for (final s in sources) {
    sqlBuf.writeln(
      'INSERT INTO legal_sources (id, authority_name, document_title, source_url, document_identifier, publication_date, retrieved_at, notes) '
      'VALUES (${q(s['id'])}, ${q(s['authority_name'])}, ${q(s['document_title'])}, ${q(s['source_url'])}, ${q(s['document_identifier'])}, ${q(s['publication_date'])}, ${q(s['retrieved_at'])}, ${q(s['notes'])});',
    );
  }
  for (final a in acts) {
    sqlBuf.writeln(
      'INSERT INTO legal_acts (id, act_code, short_name, act_name_en, act_name_hi, act_number, enactment_date, effective_date, repealed_by_act_code, transitional_note_en, transitional_note_hi, source_id, is_active_in_phase1) '
      'VALUES (${q(a['id'])}, ${q(a['act_code'])}, ${q(a['short_name'])}, ${q(a['act_name_en'])}, ${q(a['act_name_hi'])}, ${q(a['act_number'])}, ${q(a['enactment_date'])}, ${q(a['effective_date'])}, ${q(a['repealed_by_act_code'])}, ${q(a['transitional_note_en'])}, ${q(a['transitional_note_hi'])}, ${q(a['source_id'])}, ${a['is_active_in_phase1']});',
    );
  }
  for (final sec in sections) {
    sqlBuf.writeln(
      'INSERT INTO legal_sections (id, act_code, section_number, section_sort_key, chapter_number, chapter_title_en, chapter_title_hi, section_title_en, section_title_hi, legal_text_en, legal_text_hi, short_explanation_en, short_explanation_hi, keywords_en, keywords_hi, effective_date, source_id, source_url, source_document_id, verification_status, last_verified_at) '
      'VALUES (${q(sec['id'])}, ${q(sec['act_code'])}, ${q(sec['section_number'])}, ${q(sec['section_sort_key'])}, ${q(sec['chapter_number'])}, ${q(sec['chapter_title_en'])}, ${q(sec['chapter_title_hi'])}, ${q(sec['section_title_en'])}, ${q(sec['section_title_hi'])}, ${q(sec['legal_text_en'])}, ${q(sec['legal_text_hi'])}, ${q(sec['short_explanation_en'])}, ${q(sec['short_explanation_hi'])}, ${q(sec['keywords_en'])}, ${q(sec['keywords_hi'])}, ${q(sec['effective_date'])}, ${q(sec['source_id'])}, ${q(sec['source_url'])}, ${q(sec['source_document_id'])}, ${q(sec['verification_status'])}, ${q(sec['last_verified_at'])});',
    );
  }
  for (final c in correspondences) {
    sqlBuf.writeln(
      'INSERT INTO section_correspondences (id, source_section_id, target_section_id, source_act_code, target_act_code, mapping_type, mapping_explanation_en, mapping_explanation_hi, source_evidence, source_id, review_status, last_verified_at) '
      'VALUES (${q(c['id'])}, ${q(c['source_section_id'])}, ${q(c['target_section_id'])}, ${q(c['source_act_code'])}, ${q(c['target_act_code'])}, ${q(c['mapping_type'])}, ${q(c['mapping_explanation_en'])}, ${q(c['mapping_explanation_hi'])}, ${q(c['source_evidence'])}, ${q(c['source_id'])}, ${q(c['review_status'])}, ${q(c['last_verified_at'])});',
    );
  }
  for (final comp in comparisons) {
    sqlBuf.writeln(
      'INSERT INTO legal_comparisons (id, correspondence_id, previous_provision_summary_en, previous_provision_summary_hi, new_provision_summary_en, new_provision_summary_hi, wording_changes_en, punishment_changes_en, important_exceptions_en, scope_changes_en, completeness_status, verification_status, source_id, last_verified_at) '
      'VALUES (${q(comp['id'])}, ${q(comp['correspondence_id'])}, ${q(comp['previous_provision_summary_en'])}, ${q(comp['previous_provision_summary_hi'])}, ${q(comp['new_provision_summary_en'])}, ${q(comp['new_provision_summary_hi'])}, ${q(comp['wording_changes_en'])}, ${q(comp['punishment_changes_en'])}, ${q(comp['important_exceptions_en'])}, ${q(comp['scope_changes_en'])}, ${q(comp['completeness_status'])}, ${q(comp['verification_status'])}, ${q(comp['source_id'])}, ${q(comp['last_verified_at'])});',
    );
  }
  for (final inc in incidents) {
    sqlBuf.writeln(
      'INSERT INTO incident_categories (id, slug, title_en, title_hi, plain_description_en, plain_description_hi, key_elements_to_review_en, key_elements_to_review_hi, important_cautions_en, important_cautions_hi, display_order, verification_status, last_verified_at) '
      'VALUES (${q(inc['id'])}, ${q(inc['slug'])}, ${q(inc['title_en'])}, ${q(inc['title_hi'])}, ${q(inc['plain_description_en'])}, ${q(inc['plain_description_hi'])}, ${q(inc['key_elements_to_review_en'])}, ${q(inc['key_elements_to_review_hi'])}, ${q(inc['important_cautions_en'])}, ${q(inc['important_cautions_hi'])}, ${inc['display_order']}, ${q(inc['verification_status'])}, ${q(inc['last_verified_at'])});',
    );
  }
  for (final ref in incidentRefs) {
    sqlBuf.writeln(
      'INSERT INTO incident_section_references (id, incident_id, section_id, relevance_note_en, relevance_note_hi, is_primary, display_order) '
      'VALUES (${q(ref['id'])}, ${q(ref['incident_id'])}, ${q(ref['section_id'])}, ${q(ref['relevance_note_en'])}, ${q(ref['relevance_note_hi'])}, ${ref['is_primary']}, ${ref['display_order']});',
    );
  }

  final sqliteOnlySql = StringBuffer(sqlBuf.toString());
  sqliteOnlySql.writeln("INSERT INTO dataset_metadata (key, value) VALUES ('dataset_version', ${q(data['dataset_version'])});");
  sqliteOnlySql.writeln("INSERT INTO dataset_metadata (key, value) VALUES ('schema_version', ${q(data['schema_version'])});");
  sqliteOnlySql.writeln("INSERT INTO dataset_metadata (key, value) VALUES ('last_verified_at', ${q(data['last_verified_at'])});");

  // 3. Write SQLite DB using sqlite3.exe
  await outDbFile.parent.create(recursive: true);
  if (await outDbFile.exists()) await outDbFile.delete();

  final tmpSqlFile = File('$root/tools/legal_pipeline/.tmp_build.sql');
  await tmpSqlFile.writeAsString('${await schemaFile.readAsString()}\nBEGIN TRANSACTION;\n${sqliteOnlySql.toString()}\nCOMMIT;\n');

  final sqliteExe = '${Platform.environment['LOCALAPPDATA']}\\Android\\Sdk\\platform-tools\\sqlite3.exe';
  final sqlContent = await tmpSqlFile.readAsString();
  await tmpSqlFile.delete();
  final proc = await Process.start(sqliteExe, [outDbFile.path]);
  proc.stdin.write(sqlContent);
  await proc.stdin.close();
  final stderrText = await proc.stderr.transform(utf8.decoder).join();
  final exitCode = await proc.exitCode;
  if (exitCode != 0) {
    stderr.writeln('sqlite3 failed: $stderrText');
    exit(1);
  }

  // 4. Write Supabase seed SQL
  await outSeedFile.parent.create(recursive: true);
  await outSeedFile.writeAsString(
    '-- ChittorTech Police Legal Assistant — Seed Data\n'
    'SET search_path TO legal_assistant;\n\n'
    '${sqlBuf.toString()}\n',
  );

  // 5. Write Verification & Unresolved-Data Report
  await outReportFile.writeAsString(
    '# Verification & Unresolved-Data Report\n\n'
    '- **Dataset Version:** `${data['dataset_version']}`\n'
    '- **Total Sections:** ${sections.length}\n'
    '- **Total Correspondences:** ${correspondences.length}\n'
    '- **Total Comparisons:** ${comparisons.length}\n'
    '- **Incident Categories:** ${incidents.length}\n'
    '- **Validation Errors:** 0\n'
    '- **Pending Human/Gazette Verification:** ${reviewQueue.length} items\n\n'
    '## Review Queue (Pending Official Gazette PDF Import)\n'
    'Per strict non-fabrication policy, all items below remain marked `pending_verification` until verified against the downloaded official India Code / Legislative Department PDFs:\n\n'
    '${reviewQueue.join('\n')}\n',
  );

  stdout.writeln('SUCCESS: Built ${outDbFile.path} (${await outDbFile.length()} bytes), exported Supabase seed, and generated VERIFICATION_REPORT.md');
}
