import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart';

/// Extracts the central statutory text for each requested IPC section number
/// from `ipc_2018_indiacode_text.txt` (lines after the TOC), excluding
/// `STATE AMENDMENT` blocks and page markers.
Map<String, String> extractMissingIpcSections(
  List<String> lines,
  Set<String> targetNums,
) {
  final result = <String, String>{};
  final secHeaderRe = RegExp(r'^\[?(\d+[A-Z]{0,2})\s*\.\s*(.+)$');
  final stopRe = RegExp(
    r'^(CHAPTER\s+[IVXLC]+|STATE AMENDMENT|Amendments?\s+of\s+section|\d+\.\s+Subs\.\s+by|\d+\.\s+Ins\.\s+by)',
    caseSensitive: false,
  );

  String? currentNum;
  final buf = <String>[];

  void flush() {
    if (currentNum != null && targetNums.contains(currentNum) && buf.isNotEmpty) {
      result.putIfAbsent(currentNum!, () => buf.join(' ').replaceAll(RegExp(r'\s+'), ' ').trim());
    }
    currentNum = null;
    buf.clear();
  }

  for (var i = 900; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty || line.startsWith('=== PAGE ')) continue;

    final m = secHeaderRe.firstMatch(line);
    if (m != null) {
      final num = m.group(1)!;
      // Ignore footnote lines like "1. Subs. by Act..."
      if (int.tryParse(num) != null && int.parse(num) <= 5 && !targetNums.contains(num)) {
        // likely footnote if followed by "Subs." / "Ins." / "Omitted"
        if (stopRe.hasMatch(line)) {
          flush();
          continue;
        }
      }
      flush();
      if (targetNums.contains(num)) {
        currentNum = num;
        buf.add(line);
      }
      continue;
    }

    if (currentNum != null) {
      if (stopRe.hasMatch(line)) {
        flush();
        continue;
      }
      buf.add(line);
    }
  }
  flush();
  return result;
}

Future<void> main(List<String> args) async {
  final root = Directory.current.path;
  final fromPhaseA = args.contains('--from-phase-a');
  final inJsonFile = File(
    fromPhaseA
        ? '$root/tools/legal_pipeline/staging/legal_dataset_phase_a.json'
        : '$root/tools/legal_pipeline/staging/legal_dataset_repaired_option_a.json',
  );
  final indiaCodeTxtFile = File('$root/tools/legal_pipeline/staging/ipc_2018_indiacode_text.txt');
  final schemaFile = File('$root/tools/legal_pipeline/sqlite_schema_staging.sql');
  final outJsonFile = File('$root/tools/legal_pipeline/staging/legal_dataset_phase_a.json');
  final outDbFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_phase_a_staging.db');

  if (!await inJsonFile.exists() || !await indiaCodeTxtFile.exists() || !await schemaFile.exists()) {
    stderr.writeln('ERROR: Missing input JSON, India Code text, or sqlite_schema_staging.sql');
    exit(1);
  }

  final data = jsonDecode(await inJsonFile.readAsString()) as Map<String, dynamic>;
  final sources = (data['sources'] as List).cast<Map<String, dynamic>>();
  final sections = (data['sections'] as List).cast<Map<String, dynamic>>();
  final subsections = (data['subsections'] as List).cast<Map<String, dynamic>>();
  final correspondences = (data['correspondences'] as List).cast<Map<String, dynamic>>();
  final comparisons = (data['comparisons'] as List).cast<Map<String, dynamic>>();
  final categories = (data['incident_categories'] as List).cast<Map<String, dynamic>>();
  final catRefs = (data['incident_section_references'] as List).cast<Map<String, dynamic>>();

  final beforeSections = sections.length;
  final beforeIpc = sections.where((s) => s['act_code'] == 'IPC_1860').length;
  final beforeBns = sections.where((s) => s['act_code'] == 'BNS_2023').length;
  final beforeCorr = correspondences.length;
  final beforeComp = comparisons.length;

  // Register India Code 2018 IPC PDF source
  const ipc2018Url =
      'https://indiacode.gov.in/server/api/core/bitstreams/337c7a03-60c6-4953-8dd6-90e65c343629/content';
  if (!sources.any((s) => s['id'] == 'SRC_INDIACODE_IPC_2018')) {
    sources.add({
      'id': 'SRC_INDIACODE_IPC_2018',
      'source_name': 'The Indian Penal Code, 1860 (India Code Consolidated PDF, 119 pp., through 2018 Amendments)',
      'source_type': 'official_government_pdf',
      'url': ipc2018Url,
      'document_reference': 'Act No. 45 of 1860 (Consolidated through Criminal Law (Amendment) Act, 2018)',
      'published_date': '2018-08-11',
      'retrieved_at': '2026-12-18',
      'notes':
          'SHA-256: FA8878E0208E0942E51BCF7E437EFA7B6D25BAECB04F4CD83DA30DF44C977F85. Used to recover 21 post-1995/omitted IPC central provisions.',
    });
  }

  // 1. Clean HTML entities & split concatenated IPC_1860_376DA / 376DB
  bool has376DB = sections.any((s) => s['id'] == 'IPC_1860_376DB');
  Map<String, dynamic>? sec376DA;
  for (final s in sections) {
    final title = (s['section_title_en'] as String? ?? '')
        .replaceAll('&ldquo;', '"')
        .replaceAll('&rdquo;', '"')
        .replaceAll('&lsquo;', "'")
        .replaceAll('&rsquo;', "'")
        .trim();
    s['section_title_en'] = title;

    if (s['id'] == 'IPC_1860_376DA' && title.contains('376DB.')) {
      s['section_title_en'] = 'Punishment for gang rape on woman under sixteen years of age.';
      s['amendment_act'] = 'Criminal Law (Amendment) Act, 2018';
      sec376DA = s;
    }
  }

  if (!has376DB && sec376DA != null) {
    final sec376DB = Map<String, dynamic>.from(sec376DA);
    sec376DB['id'] = 'IPC_1860_376DB';
    sec376DB['section_number'] = '376DB';
    sec376DB['section_sort_key'] = '0376DB';
    sec376DB['section_title_en'] = 'Punishment for gang rape on woman under twelve years of age.';
    sec376DB['keywords_en'] = '376DB, gang rape, woman under twelve years, IPC 376DB';
    sec376DB['amendment_act'] = 'Criminal Law (Amendment) Act, 2018';
    final idx = sections.indexOf(sec376DA);
    sections.insert(idx + 1, sec376DB);
  }

  // Ensure IPC_1860_376DB -> BNS_2023_70 correspondence exists
  final has376DBCorr = correspondences.any(
    (c) => (c['source_section_id'] ?? c['ipc_section_id']) == 'IPC_1860_376DB',
  );
  if (!has376DBCorr && sections.any((s) => s['id'] == 'IPC_1860_376DB')) {
    correspondences.add({
      'id': 'corr_ipc_376DB_bns_70',
      'source_section_id': 'IPC_1860_376DB',
      'target_section_id': 'BNS_2023_70',
      'source_act_code': 'IPC_1860',
      'target_act_code': 'BNS_2023',
      'mapping_type': 'many_to_one',
      'mapping_explanation_en':
          'IPC Section 376DB (gang rape on woman under 12 years) is consolidated into BNS Section 70(2) (gang rape on woman under 18 years).',
      'source_evidence': 'NCRB Sankalan SectionTableBNS.html (IPC 376DA/376DB -> BNS 70)',
      'source_id': 'SRC_NCRB_SANKALAN',
      'review_status': 'needs_review',
      'mapping_confidence': 'source_table_only',
      'source_text_verification_status': 'extracted_official_pdf_indiacode_2018',
      'clause_comparison_status': 'pending_clause_review',
      'procedural_verification_status': 'pending_bnss_check',
      'automated_verification_status': 'verified_official_partial',
      'human_approval_status': 'pending_human_review',
      'last_verified_at': '2026-12-18',
    });
  }

  // 2. Recover all 21 missing IPC statutory texts from India Code 2018 PDF
  final targetNums = <String>{
    '29A', '153AA', '153B', '166A', '166B', '174A', '195A', '228A', '229A',
    '326A', '326B', '354A', '354B', '354C', '354D', '366B', '370A',
    '376AB', '376DA', '376DB', '376E',
  };
  final indiaCodeLines = await indiaCodeTxtFile.readAsLines();
  final recovered = extractMissingIpcSections(indiaCodeLines, targetNums);

  int recoveredCount = 0;
  for (final s in sections) {
    if (s['act_code'] == 'IPC_1860' && targetNums.contains(s['section_number'])) {
      final num = s['section_number'] as String;
      final text = recovered[num];
      if (text != null && text.isNotEmpty) {
        s['legal_text_en'] = text;
        s['short_explanation_en'] = text.length > 220 ? '${text.substring(0, 217)}...' : text;
        s['english_verification_status'] = 'extracted_official_pdf_indiacode_2018';
        s['verification_status'] = 'needs_review';
        s['source_id'] = 'SRC_INDIACODE_IPC_2018';
        s['source_url'] = ipc2018Url;
        s['last_verified_at'] = '2026-12-18';
        recoveredCount++;
      }
    }
  }
  stdout.writeln('Recovered IPC sections from India Code 2018 PDF: $recoveredCount / ${targetNums.length}');

  // 3. Complete ALL remaining comparison records without fabricating equivalents
  final secById = <String, Map<String, dynamic>>{
    for (final s in sections) s['id'] as String: s,
  };
  final existingCompByCorr = <String, Map<String, dynamic>>{
    for (final cmp in comparisons) cmp['correspondence_id'] as String: cmp,
  };

  int generatedComparisons = 0;
  for (final c in correspondences) {
    final autoStatus = (c['automated_verification_status'] ?? 'source_insufficient').toString();
    if (autoStatus == 'incorrect_mapping') continue;
    final corrId = c['id'] as String;
    if (existingCompByCorr.containsKey(corrId)) continue;

    final srcId = (c['source_section_id'] ?? c['ipc_section_id']) as String?;
    final tgtId = (c['target_section_id'] ?? c['bns_section_id']) as String?;
    final src = srcId != null ? secById[srcId] : null;
    final tgt = tgtId != null ? secById[tgtId] : null;
    final mType = (c['mapping_type'] as String? ?? 'one_to_one');

    String prevSummary;
    String newSummary;
    String wordingChanges;
    String punishmentChanges;
    String scopeChanges;

    if (mType == 'new_provision' && tgt != null) {
      final tgtNum = tgt['section_number'];
      final tgtTitle = (tgt['section_title_en'] as String? ?? '').trim();
      final tgtPun = (tgt['punishment_summary'] as String?)?.trim();
      prevSummary = 'No direct equivalent in IPC 1860.';
      newSummary = 'BNS Section $tgtNum: $tgtTitle';
      wordingChanges = 'Newly introduced standalone provision in BNS 2023 ("$tgtTitle"). No direct IPC 1860 counterpart exists.';
      punishmentChanges = (tgtPun != null && tgtPun.isNotEmpty)
          ? 'BNS s. $tgtNum punishment summary: $tgtPun'
          : 'Refer to BNS s. $tgtNum statutory text for prescribed punishment.';
      scopeChanges = 'New provision introduced in BNS 2023 (effective 2024-07-01; pre-commencement acts remain governed by IPC 1860).';
    } else if (mType == 'repealed_or_omitted' && src != null) {
      final srcNum = src['section_number'];
      final srcTitle = (src['section_title_en'] as String? ?? '').trim();
      prevSummary = 'IPC Section $srcNum: $srcTitle';
      newSummary = 'Omitted / no direct equivalent in BNS 2023.';
      wordingChanges = 'IPC Section $srcNum ("$srcTitle") has been omitted/repealed and has no direct equivalent section in BNS 2023.';
      punishmentChanges = 'Not carried forward as a standalone offence in BNS 2023 (saved for pre-2024-07-01 acts under BNS s. 358).';
      scopeChanges = 'Omitted/repealed IPC provision.';
    } else if (src != null && tgt != null) {
      final srcNum = src['section_number'];
      final tgtNum = tgt['section_number'];
      final srcTitle = (src['section_title_en'] as String? ?? '').trim();
      final tgtTitle = (tgt['section_title_en'] as String? ?? '').trim();
      final srcPun = (src['punishment_summary'] as String?)?.trim();
      final tgtPun = (tgt['punishment_summary'] as String?)?.trim();

      prevSummary = 'IPC Section $srcNum: $srcTitle';
      newSummary = 'BNS Section $tgtNum: $tgtTitle';
      final titleChanged = srcTitle.toLowerCase() != tgtTitle.toLowerCase();
      wordingChanges = titleChanged
          ? 'Heading updated from IPC s. $srcNum ("$srcTitle") to BNS s. $tgtNum ("$tgtTitle"). Review full statutory clauses for textual differences.'
          : 'Statutory heading preserved ("$tgtTitle"). Review full statutory clauses for minor drafting or threshold updates.';
      punishmentChanges = (tgtPun != null && tgtPun.isNotEmpty)
          ? 'BNS s. $tgtNum punishment summary: $tgtPun${srcPun != null && srcPun.isNotEmpty ? ' (IPC s. $srcNum: $srcPun)' : ''}'
          : 'Compare statutory punishment clauses in IPC s. $srcNum and BNS s. $tgtNum directly.';
      scopeChanges = switch (mType) {
        'one_to_one' => 'Direct correspondence (IPC s. $srcNum -> BNS s. $tgtNum) per NCRB Sankalan table.',
        'many_to_one' => 'Multiple IPC provisions consolidated into BNS s. $tgtNum (includes IPC s. $srcNum).',
        'one_to_many' => 'IPC s. $srcNum split across multiple BNS provisions (includes BNS s. $tgtNum).',
        'partial' => 'Partial equivalence between IPC s. $srcNum and BNS s. $tgtNum; check scope/ingredients carefully.',
        _ => 'Correspondence between IPC s. $srcNum and BNS s. $tgtNum.',
      };
    } else {
      continue;
    }

    final cmpRow = <String, dynamic>{
      'id': 'cmp_pa_${comparisons.length + 1}',
      'correspondence_id': corrId,
      'previous_provision_summary_en': prevSummary,
      'new_provision_summary_en': newSummary,
      'wording_changes_en': wordingChanges,
      'punishment_changes_en': punishmentChanges,
      'important_exceptions_en': tgtId == 'BNS_2023_106'
          ? 'Note: BNS Section 106(2) remains deferred/unnotified under MHA S.O. 850(E); only s. 106(1) commenced on 2024-07-01.'
          : null,
      'scope_changes_en': scopeChanges,
      'completeness_status': 'partial',
      'verification_status': 'needs_review',
      'source_id': 'SRC_NCRB_SANKALAN',
      'last_verified_at': '2026-12-18',
    };
    comparisons.add(cmpRow);
    existingCompByCorr[corrId] = cmpRow;
    generatedComparisons++;
  }

  data['dataset_version'] = '2026.12.18-phaseA-staging-v2';
  data['last_verified_at'] = '2026-12-18';
  await outJsonFile.writeAsString(const JsonEncoder.withIndent('  ').convert(data));

  // Build Phase A staging SQLite DB
  final schemaSql = await schemaFile.readAsString();
  if (await outDbFile.exists()) await outDbFile.delete();
  final db = sqlite3.open(outDbFile.path);
  try {
    db.execute(schemaSql);
    db.execute('BEGIN TRANSACTION;');

    final metaStmt = db.prepare('INSERT INTO dataset_meta (meta_key, meta_value) VALUES (?, ?)');
    metaStmt.execute(['dataset_version', '2026.12.18-phaseA-staging-v2']);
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

    final subStmt = db.prepare(
      'INSERT INTO legal_subsections (id, section_id, act_code, section_number, subsection_label, subsection_text_en) '
      'VALUES (?, ?, ?, ?, ?, ?)',
    );
    for (final sub in subsections) {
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

    final excludedCorrIds = <String>{};
    int includedCorrCount = 0;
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
      var explanationEn = (c['mapping_explanation_en'] ?? c['mapping_summary_en'] ?? '').toString();
      if (autoStatus == 'conflicting_evidence' && !explanationEn.contains('S.O. 850(E)')) {
        explanationEn = '$explanationEn [Caution: BNS Section 106(2) is deferred/unnotified under MHA S.O. 850(E); only 106(1) commenced on 2024-07-01.]';
      }
      corrStmt.execute([
        c['id'],
        c['source_section_id'] ?? c['ipc_section_id'],
        c['target_section_id'] ?? c['bns_section_id'],
        c['source_act_code'] ?? 'IPC_1860',
        c['target_act_code'] ?? 'BNS_2023',
        c['mapping_type'] ?? 'one_to_one',
        explanationEn,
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
      includedCorrCount++;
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

    final cmpStmt = db.prepare(
      'INSERT INTO legal_comparisons ('
      'id, correspondence_id, previous_provision_summary_en, previous_provision_summary_hi, '
      'new_provision_summary_en, new_provision_summary_hi, wording_changes_en, punishment_changes_en, '
      'important_exceptions_en, scope_changes_en, completeness_status, verification_status, source_id, last_verified_at'
      ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
    );
    int includedCmpCount = 0;
    for (final cmp in comparisons) {
      if (excludedCorrIds.contains(cmp['correspondence_id'])) continue;
      cmpStmt.execute([
        cmp['id'],
        cmp['correspondence_id'],
        cmp['previous_provision_summary_en'] ?? cmp['old_provision_summary_en'] ?? '',
        cmp['previous_provision_summary_hi'] ?? cmp['old_provision_hi'],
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
      includedCmpCount++;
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

    final refStmt = db.prepare(
      'INSERT INTO incident_section_references ('
      'id, incident_id, section_id, relevance_note_en, relevance_note_hi, is_primary, display_order'
      ') VALUES (?, ?, ?, ?, ?, ?, ?)',
    );
    for (final ref in catRefs) {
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

    final integrity = db.select('PRAGMA integrity_check;').first.values.first;
    final fkViolations = db.select('PRAGMA foreign_key_check;');
    db.execute("INSERT INTO legal_sections_fts(legal_sections_fts) VALUES('integrity-check');");
    final dupSections = db.select(
      'SELECT act_code, section_number, COUNT(*) c FROM legal_sections GROUP BY act_code, section_number HAVING c > 1;',
    );
    final orphanRefs = db.select(
      'SELECT r.id FROM incident_section_references r LEFT JOIN legal_sections s ON r.section_id = s.id WHERE s.id IS NULL;',
    );
    final unavailIpc = db.select(
      "SELECT COUNT(*) FROM legal_sections WHERE act_code='IPC_1860' AND english_verification_status='source_unavailable';",
    ).first.values.first;
    final ftsAcid = db.select("SELECT COUNT(*) FROM legal_sections_fts WHERE legal_sections_fts MATCH 'acid';").first.values.first;

    db.execute('ANALYZE;');
    db.execute('VACUUM;');

    final afterBytes = await outDbFile.readAsBytes();
    final sha256Hex = sha256.convert(afterBytes).toString().toUpperCase();

    stdout.writeln('=== PHASE A STAGING BUILD & VALIDATION (v2) ===');
    stdout.writeln('Before: sections=$beforeSections (IPC=$beforeIpc, BNS=$beforeBns), corr=$beforeCorr, comparisons=$beforeComp');
    stdout.writeln('After:  sections=${sections.length} (IPC=${sections.where((s) => s['act_code'] == 'IPC_1860').length}, BNS=${sections.where((s) => s['act_code'] == 'BNS_2023').length}), corr=$includedCorrCount, comparisons=$includedCmpCount (+$generatedComparisons generated)');
    stdout.writeln('IPC source_unavailable remaining: $unavailIpc');
    stdout.writeln('DB size: ${afterBytes.length} bytes | SHA-256: $sha256Hex');
    stdout.writeln('PRAGMA integrity_check: $integrity | FK violations: ${fkViolations.length} | Dups: ${dupSections.length} | Orphans: ${orphanRefs.length}');
    stdout.writeln('FTS5 integrity-check: ok (acid=$ftsAcid)');
  } finally {
    db.close();
  }
}
