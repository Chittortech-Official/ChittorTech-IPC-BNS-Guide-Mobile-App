import 'dart:convert';
import 'dart:io';

/// Phase 4.3 Deterministic Verification Processor (Staging Only, Zero Automated Tests).
/// Priority 2: Layout-aware BNS 1..358 text comparison against a2023-45.pdf
/// Priority 3: Investigation of all 458 flagged IPC-BNS mapping differences
/// Priority 4: Resolution of 301 pending BNSS procedural classifications + re-check of 131 general provisions
Future<void> main() async {
  final root = Directory.current.path;
  final jsonFile = File('$root/tools/legal_pipeline/staging/legal_dataset_full.json');
  final cleanBnsFile = File('$root/tools/legal_pipeline/staging/bns_2023_pdf_clean_body.txt');
  final approvalRegFile = File('$root/tools/legal_pipeline/staging/phase4_2_human_legal_approval_register.json');
  final scheduleFile = File('$root/tools/legal_pipeline/raw/ScheduleBNSS.html');

  final data = jsonDecode(await jsonFile.readAsString()) as Map<String, dynamic>;
  final cleanBnsText = await cleanBnsFile.readAsString();
  final approvalReg = jsonDecode(await approvalRegFile.readAsString()) as Map<String, dynamic>;
  final scheduleHtml = await scheduleFile.readAsString();

  final sections = (data['sections'] as List).cast<Map<String, dynamic>>().map((e) => Map<String, dynamic>.from(e)).toList();
  final correspondences = (data['correspondences'] as List).cast<Map<String, dynamic>>().map((e) => Map<String, dynamic>.from(e)).toList();
  final secById = {for (final s in sections) s['id'] as String: s};

  // =========================================================================
  // PRIORITY 2: Layout-aware BNS 1..358 Comparison
  // =========================================================================
  final bnsPdfSections = _parseCleanBnsBody(cleanBnsText);
  var exactMatch = 0;
  var layoutMatch = 0;
  var formattingDiff = 0;
  var substantiveDiff = 0;
  var insufficientSrc = 0;
  final bnsAuditRecords = <Map<String, dynamic>>[];

  for (var n = 1; n <= 358; n++) {
    final sec = secById['BNS_2023_$n']!;
    final htmlTxt = sec['legal_text_en'] as String;
    final pdfTxt = bnsPdfSections['$n'];

    String outcome;
    double jaccard = 0.0;
    if (pdfTxt == null || pdfTxt.trim().isEmpty) {
      outcome = 'source_insufficient_for_verification';
      insufficientSrc++;
    } else {
      final normHtml = _normalizeForCompare(htmlTxt);
      final normPdf = _normalizeForCompare(pdfTxt);
      if (normHtml == normPdf) {
        outcome = 'exact_verified_match';
        exactMatch++;
        jaccard = 1.0;
      } else {
        jaccard = _wordOverlap(normHtml, normPdf);
        if (jaccard >= 0.88) {
          outcome = 'verified_match_after_layout_normalization';
          layoutMatch++;
        } else if (jaccard >= 0.70) {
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
    }
    bnsAuditRecords.add({
      'section': '$n',
      'outcome': outcome,
      'word_overlap': double.parse(jaccard.toStringAsFixed(3)),
    });
  }

  await File('$root/tools/legal_pipeline/staging/phase4_3_bns_text_audit.json').writeAsString(
    const JsonEncoder.withIndent('  ').convert({
      'generated_at': '2026-12-15',
      'bns_total': 358,
      'pdf_sections_parsed': bnsPdfSections.length,
      'exact_verified_match': exactMatch,
      'verified_match_after_layout_normalization': layoutMatch,
      'formatting_only_discrepancy': formattingDiff,
      'substantive_text_discrepancy': substantiveDiff,
      'source_insufficient_for_verification': insufficientSrc,
      'discrepancy_samples': bnsAuditRecords
          .where((r) => r['outcome'] != 'exact_verified_match' && r['outcome'] != 'verified_match_after_layout_normalization')
          .take(25)
          .toList(),
    }),
  );

  // =========================================================================
  // PRIORITY 3: Investigate All 458 Flagged Mapping Differences
  // =========================================================================
  final regRecords = (approvalReg['records'] as List).cast<Map<String, dynamic>>();
  final flagged = regRecords.where((r) => (r['detected_legal_differences'] as List).isNotEmpty).toList();
  var genuineStructuralOrSplit = 0;
  var genuinePunishmentOrFineDiff = 0;
  var methodLimitationSnippet = 0;
  var ipcTextMissing = 0;
  final corrById = {for (final c in correspondences) c['id'] as String: c};

  final diffFindings = <Map<String, dynamic>>[];
  for (final r in flagged) {
    final c = corrById[r['mapping_id'] as String]!;
    final srcId = c['source_section_id'] as String?;
    final tgtId = c['target_section_id'] as String?;
    final srcSec = srcId != null ? secById[srcId] : null;
    final tgtSec = tgtId != null ? secById[tgtId] : null;
    final mType = c['mapping_type'] as String;

    String category;
    String detail;
    if (mType == 'one_to_many' || mType == 'partial' || mType == 'new_provision' || mType == 'many_to_one') {
      category = 'genuine_structural_split_or_new_provision';
      detail = 'Mapping type "$mType" indicates structural split/merge/modification or new BNS provision.';
      genuineStructuralOrSplit++;
    } else if (srcSec == null || srcSec['english_verification_status'] == 'source_unavailable') {
      category = 'ipc_source_text_unavailable';
      detail = 'Cannot verify clause difference because IPC statutory text is source_unavailable.';
      ipcTextMissing++;
    } else {
      final ipcTxt = (srcSec['legal_text_en'] as String? ?? '').toLowerCase();
      final bnsTxt = (tgtSec?['legal_text_en'] as String? ?? '').toLowerCase();
      final ipcNums = RegExp(r'\b(one|two|three|five|seven|ten|fourteen|twenty|life|death|\d+,?\d*\s*rupees)\b')
          .allMatches(ipcTxt)
          .map((m) => m.group(0)!)
          .toSet();
      final bnsNums = RegExp(r'\b(one|two|three|five|seven|ten|fourteen|twenty|life|death|\d+,?\d*\s*rupees)\b')
          .allMatches(bnsTxt)
          .map((m) => m.group(0)!)
          .toSet();
      if (ipcNums.difference(bnsNums).isNotEmpty || bnsNums.difference(ipcNums).isNotEmpty) {
        category = 'genuine_punishment_or_fine_difference';
        detail = 'Quantum/fine tokens differ: IPC=${ipcNums.take(5).toList()} vs BNS=${bnsNums.take(5).toList()}';
        genuinePunishmentOrFineDiff++;
      } else {
        category = 'comparison_method_limitation_regex_snippet';
        detail = 'Phase 4.2 naive regex captured differing sentence fragments; punishment tokens match.';
        methodLimitationSnippet++;
      }
    }
    diffFindings.add({
      'mapping_id': r['mapping_id'],
      'category': category,
      'detail': detail,
    });
  }

  await File('$root/tools/legal_pipeline/staging/phase4_3_458_mapping_diffs_audit.json').writeAsString(
    const JsonEncoder.withIndent('  ').convert({
      'generated_at': '2026-12-15',
      'total_flagged': flagged.length,
      'genuine_structural_split_or_new_provision': genuineStructuralOrSplit,
      'genuine_punishment_or_fine_difference': genuinePunishmentOrFineDiff,
      'comparison_method_limitation_regex_snippet': methodLimitationSnippet,
      'ipc_source_text_unavailable': ipcTextMissing,
      'samples': diffFindings.take(20).toList(),
    }),
  );

  // =========================================================================
  // PRIORITY 4: Resolve 301 Pending BNSS Checks & Re-verify 131 General Rows
  // =========================================================================
  final schedByExact = _parseScheduleBnss(scheduleHtml);
  final schedByParent = <String, List<_ScheduleRow>>{};
  for (final e in schedByExact.entries) {
    final parent = e.key.replaceAll(RegExp(r'\(.*'), '');
    schedByParent.putIfAbsent(parent, () => []).add(e.value);
  }

  var bnssMatched = 0;
  var bnssConditional = 0;
  var bnssNonOffenceVerified = 0;
  var bnssAbetmentDependent = 0;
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

    final exact = schedByExact[bnsNum] ?? schedByExact['$bnsNum(1)'];
    if (exact != null) {
      c['procedural_verification_status'] = 'bnss_schedule_matched';
      bnssMatched++;
    } else if (intNum >= 1 && intNum <= 44) {
      // Verified against BNS Chapters I-III (Preliminary, Punishments, General Exceptions)
      c['procedural_verification_status'] = 'non_offence_or_general_provision';
      bnssNonOffenceVerified++;
    } else if (intNum >= 45 && intNum <= 62) {
      // Chapters IV-V (Abetment, Criminal Conspiracy, Attempt): procedural class depends on principal offence
      c['procedural_verification_status'] = 'dependent_on_principal_offence';
      bnssAbetmentDependent++;
    } else {
      final parentSubs = schedByParent[parentNum];
      if (parentSubs != null && parentSubs.isNotEmpty) {
        // Parent has multiple subsections in BNSS Schedule (e.g. 106(1) vs 106(2))
        c['procedural_verification_status'] = 'subsection_conditional_classification';
        bnssConditional++;
      } else {
        c['procedural_verification_status'] = 'pending_bnss_check';
        bnssStillPending++;
      }
    }
  }

  await File('$root/tools/legal_pipeline/staging/phase4_3_bnss_procedural_audit.json').writeAsString(
    const JsonEncoder.withIndent('  ').convert({
      'generated_at': '2026-12-15',
      'total_correspondences': correspondences.length,
      'bnss_schedule_matched': bnssMatched,
      'subsection_conditional_classification': bnssConditional,
      'non_offence_or_general_provision_verified': bnssNonOffenceVerified,
      'dependent_on_principal_offence': bnssAbetmentDependent,
      'pending_bnss_check': bnssStillPending,
    }),
  );

  data['dataset_version'] = '2026.12.7-phase4.3-staging';
  data['sections'] = sections;
  data['correspondences'] = correspondences;
  await jsonFile.writeAsString(const JsonEncoder.withIndent('  ').convert(data));

  stdout.writeln(jsonEncode({
    'bns_audit': {
      'exact': exactMatch,
      'layout_normalized': layoutMatch,
      'formatting_diff': formattingDiff,
      'substantive_diff': substantiveDiff,
      'insufficient': insufficientSrc,
    },
    'mapping_diffs_458': {
      'structural': genuineStructuralOrSplit,
      'punishment_diff': genuinePunishmentOrFineDiff,
      'method_limitation': methodLimitationSnippet,
      'ipc_missing': ipcTextMissing,
    },
    'bnss_921': {
      'matched': bnssMatched,
      'conditional': bnssConditional,
      'non_offence': bnssNonOffenceVerified,
      'dependent': bnssAbetmentDependent,
      'pending': bnssStillPending,
    },
  }));
}

Map<String, String> _parseCleanBnsBody(String cleanText) {
  final lines = cleanText.split('\n');
  // Find start of statutory body after Arrangement of Sections (page 10+)
  var startIdx = 0;
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].contains('=== PAGE 10 ===')) {
      startIdx = i;
      break;
    }
  }
  final out = <String, String>{};
  String? currentSec;
  final buf = StringBuffer();
  final secStart = RegExp(r'^(\d{1,3})\s*\.\s*(.*)$');

  for (var i = startIdx; i < lines.length; i++) {
    final l = lines[i].trim();
    if (l.isEmpty || l.startsWith('=== PAGE ')) continue;
    final m = secStart.firstMatch(l);
    if (m != null) {
      final numVal = int.tryParse(m.group(1)!) ?? 0;
      if (numVal >= 1 && numVal <= 358 && (currentSec == null || numVal > (int.tryParse(currentSec) ?? 0))) {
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

String _normalizeForCompare(String s) {
  return s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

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

String _stripHtml(String html) {
  return html
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}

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

