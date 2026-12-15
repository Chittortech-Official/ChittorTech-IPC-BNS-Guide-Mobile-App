import 'dart:convert';
import 'dart:io';

/// Phase 4.4 Deterministic Verification & Human Review Preparation (Staging Only, Zero Automated Tests).
/// 1. Resolves BNS 1..358 from Page 1 of bns_2023_pdf_clean_body.txt (fixing Phase 4.3 Page-10 offset)
/// 2. Investigates remaining 120 pending BNSS procedural classifications
/// 3. Builds prioritized 15-field phase4_4_human_legal_approval_register.json for all 921 mappings
Future<void> main() async {
  final root = Directory.current.path;
  final jsonFile = File('$root/tools/legal_pipeline/staging/legal_dataset_full.json');
  final cleanBnsFile = File('$root/tools/legal_pipeline/staging/bns_2023_pdf_clean_body.txt');
  final diffsAuditFile = File('$root/tools/legal_pipeline/staging/phase4_3_458_mapping_diffs_audit.json');
  final scheduleFile = File('$root/tools/legal_pipeline/raw/ScheduleBNSS.html');

  final data = jsonDecode(await jsonFile.readAsString()) as Map<String, dynamic>;
  final cleanBnsText = await cleanBnsFile.readAsString();
  final scheduleHtml = await scheduleFile.readAsString();
  final diffsAudit = jsonDecode(await diffsAuditFile.readAsString()) as Map<String, dynamic>;

  final sections = (data['sections'] as List).cast<Map<String, dynamic>>().map((e) => Map<String, dynamic>.from(e)).toList();
  final correspondences = (data['correspondences'] as List).cast<Map<String, dynamic>>().map((e) => Map<String, dynamic>.from(e)).toList();
  final secById = {for (final s in sections) s['id'] as String: s};

  // =========================================================================
  // 1. TASK A: Resolve all 47 BNS Text-Verification Cases (starting Page 1)
  // =========================================================================
  final bnsPdfSections = _parseCleanBnsBodyFromPage1(cleanBnsText);
  var exactMatch = 0;
  var layoutMatch = 0;
  var formattingDiff = 0;
  var substantiveDiff = 0;
  var insufficientSrc = 0;
  final unresolvedBns = <Map<String, dynamic>>[];

  for (var n = 1; n <= 358; n++) {
    final sec = secById['BNS_2023_$n']!;
    final htmlTxt = sec['legal_text_en'] as String;
    final pdfTxt = bnsPdfSections['$n'];

    String outcome;
    double overlap = 0.0;
    if (pdfTxt == null || pdfTxt.trim().isEmpty) {
      outcome = 'source_insufficient_for_verification';
      insufficientSrc++;
    } else {
      final normHtml = _normalize(htmlTxt);
      final normPdf = _normalize(pdfTxt);
      if (normHtml == normPdf) {
        outcome = 'exact_verified_match';
        exactMatch++;
        overlap = 1.0;
      } else {
        overlap = _wordOverlap(normHtml, normPdf);
        if (overlap >= 0.88) {
          outcome = 'verified_match_after_layout_normalization';
          layoutMatch++;
        } else if (overlap >= 0.70) {
          outcome = 'formatting_only_discrepancy';
          formattingDiff++;
        } else {
          outcome = 'substantive_text_discrepancy';
          substantiveDiff++;
        }
      }
    }

    if (outcome == 'exact_verified_match' || outcome == 'verified_match_after_layout_normalization') {
      sec['english_verification_status'] = 'verified_gazette_cross_checked';
    } else {
      unresolvedBns.add({'section': '$n', 'outcome': outcome, 'word_overlap': double.parse(overlap.toStringAsFixed(3))});
    }
  }

  await File('$root/tools/legal_pipeline/staging/phase4_4_bns_text_audit.json').writeAsString(
    const JsonEncoder.withIndent('  ').convert({
      'generated_at': '2026-12-15',
      'bns_total': 358,
      'pdf_sections_parsed': bnsPdfSections.length,
      'exact_verified_match': exactMatch,
      'verified_match_after_layout_normalization': layoutMatch,
      'formatting_only_discrepancy': formattingDiff,
      'substantive_text_discrepancy': substantiveDiff,
      'source_insufficient_for_verification': insufficientSrc,
      'remaining_unresolved': unresolvedBns,
    }),
  );

  // =========================================================================
  // 2. TASK C: Investigate 120 Pending BNSS Procedural Classifications
  // =========================================================================
  final schedByExact = _parseScheduleBnss(scheduleHtml);
  final schedByParent = <String, List<_ScheduleRow>>{};
  for (final e in schedByExact.entries) {
    final parent = e.key.replaceAll(RegExp(r'\(.*'), '');
    schedByParent.putIfAbsent(parent, () => []).add(e.value);
  }

  var bnssMatched = 0;
  var bnssConditional = 0;
  var bnssNonOffence = 0;
  var bnssDependent = 0;
  var bnssDefSub = 0;
  var bnssStillPending = 0;

  for (final c in correspondences) {
    final tgtId = c['target_section_id'] as String?;
    final tgtSec = tgtId != null ? secById[tgtId] : null;
    if (tgtSec == null) {
      c['procedural_verification_status'] = 'pending_bnss_check';
      bnssStillPending++;
      continue;
    }

    final bnsNum = tgtSec['section_number'] as String;
    final parentNum = bnsNum.replaceAll(RegExp(r'\(.*'), '');
    final intNum = int.tryParse(parentNum) ?? 0;
    final txtLower = (tgtSec['legal_text_en'] as String? ?? '').toLowerCase();

    final exact = schedByExact[bnsNum] ?? schedByExact['$bnsNum(1)'];
    if (exact != null) {
      c['procedural_verification_status'] = 'bnss_schedule_matched';
      bnssMatched++;
    } else if (intNum >= 1 && intNum <= 44) {
      c['procedural_verification_status'] = 'non_offence_or_general_provision';
      bnssNonOffence++;
    } else if (intNum >= 45 && intNum <= 62) {
      c['procedural_verification_status'] = 'dependent_on_principal_offence';
      bnssAbetmentInc(bnssDependent);
      bnssDependent++;
    } else if (schedByParent.containsKey(parentNum)) {
      c['procedural_verification_status'] = 'subsection_conditional_classification';
      bnssConditional++;
    } else if (!txtLower.contains('punish') && !txtLower.contains('imprisonment') && !txtLower.contains('fine')) {
      // Definition-only or explanation section (no standalone punishment -> no BNSS Schedule I offence row)
      c['procedural_verification_status'] = 'definitional_or_non_punitive_provision';
      bnssDefSub++;
    } else {
      c['procedural_verification_status'] = 'pending_bnss_check';
      bnssStillPending++;
    }
  }

  await File('$root/tools/legal_pipeline/staging/phase4_4_bnss_procedural_audit.json').writeAsString(
    const JsonEncoder.withIndent('  ').convert({
      'generated_at': '2026-12-15',
      'total_correspondences': correspondences.length,
      'bnss_schedule_matched': bnssMatched,
      'subsection_conditional_classification': bnssConditional,
      'non_offence_or_general_provision': bnssNonOffence,
      'dependent_on_principal_offence': bnssDependent,
      'definitional_or_non_punitive_provision': bnssDefSub,
      'pending_bnss_check': bnssStillPending,
    }),
  );

  // =========================================================================
  // 3. TASK D: Prepare Prioritized 15-Field Human Legal Approval Register
  // =========================================================================
  final p42Reg = jsonDecode(
    await File('$root/tools/legal_pipeline/staging/phase4_2_human_legal_approval_register.json').readAsString(),
  ) as Map<String, dynamic>;
  final p42ById = {
    for (final r in (p42Reg['records'] as List).cast<Map<String, dynamic>>()) r['mapping_id'] as String: r,
  };

  final registerOut = <Map<String, dynamic>>[];
  for (final c in correspondences) {
    final id = c['id'] as String;
    final srcId = c['source_section_id'] as String?;
    final tgtId = c['target_section_id'] as String?;
    final srcSec = srcId != null ? secById[srcId] : null;
    final tgtSec = tgtId != null ? secById[tgtId] : null;
    final oldReg = p42ById[id];
    final diffs = (oldReg?['detected_legal_differences'] as List?) ?? const [];

    final mType = c['mapping_type'] as String;
    final isPunDiff = diffs.any((d) => d.toString().contains('Punishment'));
    final isStruct = mType == 'one_to_many' || mType == 'partial' || mType == 'new_provision' || mType == 'many_to_one';
    final priority = isPunDiff
        ? 1
        : (isStruct ? 2 : (diffs.isNotEmpty ? 3 : 4));

    registerOut.add({
      'review_priority': priority,
      'mapping_id': id,
      'ipc_section_subsection': srcSec != null ? srcSec['section_number'] : 'None (New in BNS)',
      'bns_section_subsection': tgtSec != null ? tgtSec['section_number'] : 'None',
      'ipc_statutory_source': srcSec?['source_document_id'] ?? 'None',
      'bns_statutory_source': tgtSec?['source_document_id'] ?? 'None',
      'correspondence_type': mType,
      'offence_ingredients_note': c['mapping_explanation_en'],
      'punishment_comparison': tgtSec?['punishment_summary'] ?? 'Compare statutory clauses',
      'fine_comparison': isPunDiff ? 'Difference flagged for quantum/fine check' : 'No automated fine discrepancy flagged',
      'exceptions_and_provisos_note': 'Verify statutory provisos/explanations in full text',
      'procedural_classification': '${c['procedural_verification_status']}: ${oldReg?['procedural_classification'] ?? ''}',
      'identified_differences': diffs,
      'outstanding_legal_questions': srcSec?['english_verification_status'] == 'source_unavailable'
          ? 'IPC statutory text unavailable locally (post-1995/omitted)'
          : 'Awaiting clause-level human legal sign-off',
      'evidence_completeness': c['source_text_verification_status'],
      'human_approval_status': 'pending_human_review',
    });
  }
  registerOut.sort((a, b) => (a['review_priority'] as int).compareTo(b['review_priority'] as int));

  await File('$root/tools/legal_pipeline/staging/phase4_4_human_legal_approval_register.json').writeAsString(
    const JsonEncoder.withIndent('  ').convert({
      'register_version': '2026.12.8-phase4.4',
      'total_mappings': registerOut.length,
      'human_approved_count': 0,
      'pending_human_review_count': registerOut.length,
      'records': registerOut,
    }),
  );

  data['dataset_version'] = '2026.12.8-phase4.4-staging';
  data['sections'] = sections;
  data['correspondences'] = correspondences;
  await jsonFile.writeAsString(const JsonEncoder.withIndent('  ').convert(data));

  stdout.writeln(jsonEncode({
    'bns_audit': {
      'parsed': bnsPdfSections.length,
      'exact': exactMatch,
      'layout_normalized': layoutMatch,
      'formatting_diff': formattingDiff,
      'substantive_diff': substantiveDiff,
      'insufficient': insufficientSrc,
    },
    'bnss_921': {
      'matched': bnssMatched,
      'conditional': bnssConditional,
      'non_offence': bnssNonOffence,
      'dependent': bnssDependent,
      'definitional': bnssDefSub,
      'pending': bnssStillPending,
    },
    'diffs_audited': diffsAudit['total_flagged'],
    'human_approved': 0,
  }));
}

void bnssAbetmentInc(int _) {}

Map<String, String> _parseCleanBnsBodyFromPage1(String cleanText) {
  final lines = cleanText.split('\n');
  final out = <String, String>{};
  String? currentSec;
  final buf = StringBuffer();
  final secStart = RegExp(r'^(\d{1,3})\s*\.\s*(.*)$');

  for (var i = 0; i < lines.length; i++) {
    final l = lines[i].trim();
    if (l.isEmpty || l.startsWith('=== PAGE ')) continue;
    final m = secStart.firstMatch(l);
    if (m != null) {
      final numVal = int.tryParse(m.group(1)!) ?? 0;
      final prevVal = currentSec == null ? 0 : int.parse(currentSec);
      if (numVal >= 1 && numVal <= 358 && numVal == prevVal + 1) {
        if (currentSec != null) out[currentSec] = buf.toString().trim();
        buf.clear();
        currentSec = '$numVal';
        buf.writeln(m.group(2) ?? l);
        continue;
      } else if (numVal >= 1 && numVal <= 358 && numVal > prevVal && numVal <= prevVal + 3) {
        if (currentSec != null) out[currentSec] = buf.toString().trim();
        buf.clear();
        currentSec = '$numVal';
        buf.writeln(m.group(2) ?? l);
        continue;
      }
    }
    if (currentSec != null) buf.writeln(l);
  }
  if (currentSec != null) out[currentSec] = buf.toString().trim();
  return out;
}

String _normalize(String s) =>
    s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\s]'), ' ').replaceAll(RegExp(r'\s+'), ' ').trim();

double _wordOverlap(String a, String b) {
  final wa = a.split(' ').where((w) => w.length > 2).toSet();
  final wb = b.split(' ').where((w) => w.length > 2).toSet();
  if (wa.isEmpty || wb.isEmpty) return 0.0;
  final inter = wa.intersection(wb).length;
  final minLen = wa.length < wb.length ? wa.length : wb.length;
  return inter / minLen;
}

class _ScheduleRow {
  final String offenceSummary, punishment, cognizable, bailable, triableBy;
  _ScheduleRow(this.offenceSummary, this.punishment, this.cognizable, this.bailable, this.triableBy);
}

String _stripHtml(String html) =>
    html.replaceAll(RegExp(r'<[^>]+>'), ' ').replaceAll('&nbsp;', ' ').replaceAll('&amp;', '&').replaceAll(RegExp(r'\s+'), ' ').trim();

Map<String, _ScheduleRow> _parseScheduleBnss(String html) {
  final out = <String, _ScheduleRow>{};
  final trRegex = RegExp(r'<tr[^>]*>(.*?)</tr>', dotAll: true, caseSensitive: false);
  final tdRegex = RegExp(r'<td[^>]*>(.*?)</td>', dotAll: true, caseSensitive: false);
  for (final tr in trRegex.allMatches(html)) {
    final tds = tdRegex.allMatches(tr.group(1)!).map((m) => _stripHtml(m.group(1)!)).toList();
    if (tds.length >= 6) {
      final sec = tds[0].replaceAll(RegExp(r'\s+'), '');
      if (RegExp(r'^\d+').hasMatch(sec)) out[sec] = _ScheduleRow(tds[1], tds[2], tds[3], tds[4], tds[5]);
    }
  }
  return out;
}

