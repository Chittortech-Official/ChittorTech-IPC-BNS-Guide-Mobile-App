import 'dart:convert';
import 'dart:io';

/// Strict automated Hindi OCR quality validator.
/// Rejects sections with excessive Latin/ASCII OCR noise or insufficient Devanagari text.
({bool passed, double devaRatio, String reason, String cleaned}) validateHindiOcrText(String raw) {
  var text = raw
      .replaceAll(RegExp(r'===\s*PAGE\s*\d+\s*==='), '')
      .replaceAll(RegExp(r'भारत का राजपत्र असाधारण\s*\d*'), '')
      .replaceAll(RegExp(r'अनुभाग\s*\d*क?\s*\]?'), '')
      .replaceAll(RegExp(r'Page\s+\d+\s+of\s+\d+', caseSensitive: false), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  if (text.length < 25) {
    return (passed: false, devaRatio: 0.0, reason: 'too_short (${text.length} chars)', cleaned: text);
  }

  final devaMatches = RegExp(r'[\u0900-\u097F]').allMatches(text).length;
  final latinMatches = RegExp(r'[A-Za-z]').allMatches(text).length;
  final totalLetters = devaMatches + latinMatches;
  final ratio = totalLetters == 0 ? 0.0 : devaMatches / totalLetters;

  // Reject any Latin OCR corruption tokens (e.g., cant, wn, aan, Aa, CART, GANT)
  final strayLatin = RegExp(r'\b(?!IPC\b|BNS\b|BNSS\b|BSA\b)[A-Za-z]{2,}\b').allMatches(text).length;

  if (devaMatches < 20 || ratio < 0.96 || strayLatin > 0) {
    return (
      passed: false,
      devaRatio: ratio,
      reason: 'ocr_purity_failed (deva=$devaMatches, latin=$latinMatches, stray=$strayLatin, ratio=${ratio.toStringAsFixed(2)})',
      cleaned: text,
    );
  }

  return (passed: true, devaRatio: ratio, reason: 'ok', cleaned: text);
}

Map<int, String> parseBnsHindiSections(List<String> lines) {
  final map = <int, String>{};
  final headerRe = RegExp(r'^\s*(\d{1,3})\.\s*(.*)$');
  int? currentNum;
  final buf = <String>[];

  void flush() {
    if (currentNum != null && buf.isNotEmpty) {
      map.putIfAbsent(currentNum!, () => buf.join(' ').trim());
    }
    currentNum = null;
    buf.clear();
  }

  bool inBody = false;
  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    if (line.startsWith('=== PAGE 10 ===')) inBody = true;
    if (!inBody) continue;
    if (line.startsWith('=== PAGE ')) continue;

    final m = headerRe.firstMatch(line);
    if (m != null) {
      final n = int.tryParse(m.group(1)!);
      if (n != null && n >= 1 && n <= 358) {
        // Sequential sanity: avoid false matches on random list numbers far from currentNum
        if (currentNum == null || (n >= currentNum! && n <= currentNum! + 5) || n > 10) {
          flush();
          currentNum = n;
          final rest = m.group(2)!.trim();
          if (rest.isNotEmpty) buf.add(rest);
          continue;
        }
      }
    }
    if (currentNum != null) {
      buf.add(line);
    }
  }
  flush();
  return map;
}

Map<String, String> parseIpcHindiSections(List<String> lines) {
  final map = <String, String>{};
  final headerRe = RegExp(r'^\s*(?:धारा\s*)?(\d{1,3}[A-Z]?)\s*[.\-–—]\s*(.+)$');
  String? currentNum;
  final buf = <String>[];

  void flush() {
    if (currentNum != null && buf.isNotEmpty) {
      map.putIfAbsent(currentNum!, () => buf.join(' ').trim());
    }
    currentNum = null;
    buf.clear();
  }

  bool inBody = false;
  for (final rawLine in lines) {
    final line = rawLine.trim();
    if (line.isEmpty) continue;
    if (line.startsWith('=== PAGE 20 ===')) inBody = true;
    if (!inBody) continue;
    if (line.startsWith('=== PAGE ')) continue;

    final m = headerRe.firstMatch(line);
    if (m != null) {
      final numStr = m.group(1)!;
      final base = int.tryParse(numStr.replaceAll(RegExp(r'[A-Z]+'), ''));
      if (base != null && base >= 1 && base <= 511) {
        flush();
        currentNum = numStr;
        buf.add(m.group(2)!.trim());
        continue;
      }
    }
    if (currentNum != null) {
      buf.add(line);
    }
  }
  flush();
  return map;
}

Future<void> main() async {
  final root = Directory.current.path;
  final jsonFile = File('$root/tools/legal_pipeline/staging/legal_dataset_phase_a.json');
  final bnsOcrFile = File('$root/tools/legal_pipeline/staging/bns_2023_hindi_ocr.txt');
  final ipcOcrFile = File('$root/tools/legal_pipeline/staging/ipc_1860_hindi_ocr.txt');
  final reportJsonFile = File('$root/tools/legal_pipeline/staging/hindi_ocr_validation_summary.json');

  final data = jsonDecode(await jsonFile.readAsString()) as Map<String, dynamic>;
  final sections = (data['sections'] as List).cast<Map<String, dynamic>>();
  final correspondences = (data['correspondences'] as List).cast<Map<String, dynamic>>();
  final comparisons = (data['comparisons'] as List).cast<Map<String, dynamic>>();

  final bnsParsed = parseBnsHindiSections(await bnsOcrFile.readAsLines());
  final ipcParsed = parseIpcHindiSections(await ipcOcrFile.readAsLines());

  int bnsAccepted = 0, bnsRejected = 0, bnsMissing = 0;
  int ipcAccepted = 0, ipcRejected = 0, ipcMissing = 0;
  final rejectedDetails = <Map<String, dynamic>>[];

  for (final s in sections) {
    final act = s['act_code'] as String;
    final numStr = s['section_number'] as String;
    if (act == 'BNS_2023') {
      final n = int.tryParse(numStr);
      if (n == null || !bnsParsed.containsKey(n)) {
        bnsMissing++;
        continue;
      }
      final val = validateHindiOcrText(bnsParsed[n]!);
      if (val.passed) {
        s['legal_text_hi'] = val.cleaned;
        s['hindi_verification_status'] = 'ocr_extracted_needs_review';
        bnsAccepted++;
      } else {
        bnsRejected++;
        rejectedDetails.add({'id': s['id'], 'reason': val.reason});
      }
    } else if (act == 'IPC_1860') {
      if (!ipcParsed.containsKey(numStr)) {
        ipcMissing++;
        continue;
      }
      final val = validateHindiOcrText(ipcParsed[numStr]!);
      if (val.passed) {
        s['legal_text_hi'] = val.cleaned;
        s['hindi_verification_status'] = 'ocr_extracted_needs_review';
        ipcAccepted++;
      } else {
        ipcRejected++;
        rejectedDetails.add({'id': s['id'], 'reason': val.reason});
      }
    }
  }

  // Populate Hindi fields on legal_comparisons & correspondences using structured Hindi templates
  final secById = <String, Map<String, dynamic>>{for (final s in sections) s['id'] as String: s};
  final corrById = <String, Map<String, dynamic>>{for (final c in correspondences) c['id'] as String: c};

  int compHiPopulated = 0;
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
    final bnsTitleFallback = (bnsTitleHi != null && bnsTitleHi.isNotEmpty) ? bnsTitleHi : (tgt?['section_title_en'] ?? '');
    final ipcTitleFallback = (ipcTitleHi != null && ipcTitleHi.isNotEmpty) ? ipcTitleHi : (src?['section_title_en'] ?? '');

    if (mType == 'new_provision') {
      cmp['previous_provision_summary_hi'] = 'IPC 1860 में कोई सीधा समकक्ष प्रावधान नहीं।';
      cmp['new_provision_summary_hi'] = 'BNS धारा $bnsNum: $bnsTitleFallback';
      cmp['wording_changes_hi'] = 'BNS 2023 में नया स्वतंत्र प्रावधान जोड़ा गया है। पूर्ववर्ती IPC 1860 में इसका कोई सीधा समकक्ष नहीं था।';
      cmp['punishment_changes_hi'] = 'निर्धारित दंड के लिए BNS धारा $bnsNum का वैधानिक पाठ देखें।';
      cmp['scope_changes_hi'] = 'BNS 2023 (दिनांक 01/07/2024 से प्रभावी) में नया प्रावधान।';
    } else if (mType == 'repealed_or_omitted') {
      cmp['previous_provision_summary_hi'] = 'IPC धारा $ipcNum: $ipcTitleFallback';
      cmp['new_provision_summary_hi'] = 'BNS 2023 में लोप / कोई सीधा समकक्ष नहीं।';
      cmp['wording_changes_hi'] = 'IPC धारा $ipcNum को BNS 2023 में निरस्त/लोप किया गया है।';
      cmp['punishment_changes_hi'] = 'BNS 2023 में स्वतंत्र अपराध के रूप में आगे नहीं बढ़ाया गया (01/07/2024 से पूर्व के मामलों में BNS धारा 358 के अधीन IPC लागू)।';
      cmp['scope_changes_hi'] = 'निरस्त या लोपित IPC प्रावधान।';
    } else {
      cmp['previous_provision_summary_hi'] = 'IPC धारा $ipcNum: $ipcTitleFallback';
      cmp['new_provision_summary_hi'] = 'BNS धारा $bnsNum: $bnsTitleFallback';
      cmp['wording_changes_hi'] = 'IPC धारा $ipcNum और BNS धारा $bnsNum के मुख्य वैधानिक पाठ तथा उपबंधों की तुलना करें (विधिक समीक्षा लंबित)।';
      cmp['punishment_changes_hi'] = 'दंड अवधि और जुर्माने में संभावित अंतर के लिए दोनों धाराओं के दंड प्रावधानों का मिलान करें।';
      cmp['scope_changes_hi'] = switch (mType) {
        'one_to_one' => 'NCRB संकलन तालिका के अनुसार सीधा मिलान (BNS $bnsNum ↔ IPC $ipcNum)।',
        'many_to_one' => 'एकाधिक IPC प्रावधानों को BNS धारा $bnsNum में समाहित किया गया है (IPC $ipcNum सहित)।',
        'one_to_many' => 'IPC धारा $ipcNum को एकाधिक BNS प्रावधानों में विभाजित किया गया है (BNS $bnsNum सहित)।',
        'partial' => 'BNS धारा $bnsNum और IPC धारा $ipcNum के बीच आंशिक समकक्षता; दायरे में अंतर की जांच करें।',
        _ => 'BNS धारा $bnsNum और IPC धारा $ipcNum के बीच तुलनात्मक संदर्भ।',
      };
    }
    if (tgtId == 'BNS_2023_106') {
      cmp['important_exceptions_hi'] =
          'नोट: गृह मंत्रालय की अधिसूचना S.O. 850(E) के तहत BNS धारा 106(2) अभी स्थगित/अधिसूचित नहीं है; दिनांक 01/07/2024 से केवल धारा 106(1) लागू हुई है।';
    }
    compHiPopulated++;
  }

  await jsonFile.writeAsString(const JsonEncoder.withIndent('  ').convert(data));
  await reportJsonFile.writeAsString(const JsonEncoder.withIndent('  ').convert({
    'bns_ocr_parsed': bnsParsed.length,
    'bns_accepted': bnsAccepted,
    'bns_rejected': bnsRejected,
    'bns_missing': bnsMissing,
    'ipc_ocr_parsed': ipcParsed.length,
    'ipc_accepted': ipcAccepted,
    'ipc_rejected': ipcRejected,
    'ipc_missing': ipcMissing,
    'comparisons_hi_populated': compHiPopulated,
    'rejected_sample': rejectedDetails.take(30).toList(),
  }));

  stdout.writeln('=== HINDI OCR VALIDATION SUMMARY ===');
  stdout.writeln('BNS_2023: parsed=${bnsParsed.length}, accepted=$bnsAccepted, rejected=$bnsRejected, missing=$bnsMissing');
  stdout.writeln('IPC_1860: parsed=${ipcParsed.length}, accepted=$ipcAccepted, rejected=$ipcRejected, missing=$ipcMissing');
  stdout.writeln('Comparisons Hindi populated: $compHiPopulated / ${comparisons.length}');
}

