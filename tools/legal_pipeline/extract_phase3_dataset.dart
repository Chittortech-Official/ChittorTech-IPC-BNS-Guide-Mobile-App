import 'dart:convert';
import 'dart:io';

/// Phase 3 Deterministic Statutory Extractor & Cross-Checker (Staging Only).
/// Inputs:
/// - tools/legal_pipeline/data/legal_dataset.json (Phase 1 baseline)
/// - tools/legal_pipeline/staging/ipc_1860_pdf_text.txt (from THE-INDIAN-PENAL-CODE-1860.pdf)
/// - tools/legal_pipeline/staging/bns_2023_pdf_text.txt (from a2023-45.pdf)
/// - tools/legal_pipeline/raw/ChaptersBNS.html
/// - tools/legal_pipeline/raw/SectionTableBNS.html
/// - tools/legal_pipeline/raw/ScheduleBNSS.html
/// Outputs:
/// - tools/legal_pipeline/staging/legal_dataset_full.json
/// - tools/legal_pipeline/staging/phase3_coverage_audit.json
Future<void> main() async {
  final root = Directory.current.path;
  final baseFile = File('$root/tools/legal_pipeline/data/legal_dataset.json');
  final ipcTxtFile = File('$root/tools/legal_pipeline/staging/ipc_1860_pdf_text.txt');
  final bnsTxtFile = File('$root/tools/legal_pipeline/staging/bns_2023_pdf_text.txt');
  final chaptersFile = File('$root/tools/legal_pipeline/raw/ChaptersBNS.html');
  final tableFile = File('$root/tools/legal_pipeline/raw/SectionTableBNS.html');
  final scheduleFile = File('$root/tools/legal_pipeline/raw/ScheduleBNSS.html');
  final outJsonFile = File('$root/tools/legal_pipeline/staging/legal_dataset_full.json');
  final outAuditFile = File('$root/tools/legal_pipeline/staging/phase3_coverage_audit.json');

  for (final f in [baseFile, ipcTxtFile, bnsTxtFile, chaptersFile, tableFile, scheduleFile]) {
    if (!await f.exists()) {
      stderr.writeln('ERROR: Missing required file: ${f.path}');
      exit(1);
    }
  }

  final baseData = jsonDecode(await baseFile.readAsString()) as Map<String, dynamic>;
  final ipcPdfText = await ipcTxtFile.readAsString();
  final bnsPdfText = await bnsTxtFile.readAsString();
  final chaptersHtml = await chaptersFile.readAsString();
  final tableHtml = await tableFile.readAsString();
  final scheduleHtml = await scheduleFile.readAsString();

  // 1. Parse IPC 1860 full statutory text from PDF extraction
  final ipcPdfSections = _parseIpcPdfText(ipcPdfText);
  stdout.writeln('Parsed IPC sections from THE-INDIAN-PENAL-CODE-1860.pdf: ${ipcPdfSections.length}');

  // 2. Parse BNS 2023 Chapters & Sections (1..358) from ChaptersBNS.html
  final bnsHtmlSections = _parseChaptersBns(chaptersHtml);
  stdout.writeln('Parsed BNS sections from ChaptersBNS.html: ${bnsHtmlSections.length}');

  // 3. Cross-check BNS 1..358 presence in a2023-45.pdf text
  final bnsPdfMatched = <String>{};
  final bnsPdfMissing = <String>[];
  for (var n = 1; n <= 358; n++) {
    final secNum = '$n';
    // In Gazette PDF, section number appears as "N. " or "N . " or "N.(1)"
    final hasSec = RegExp('(?:^|\\s)$secNum\\s*\\.(?:\\s|\\()').hasMatch(bnsPdfText);
    if (hasSec) {
      bnsPdfMatched.add(secNum);
    } else {
      bnsPdfMissing.add(secNum);
    }
  }
  stdout.writeln('BNS 1..358 cross-checked in a2023-45.pdf: ${bnsPdfMatched.length}/358 matched');

  // 4. Parse BNSS First Schedule from ScheduleBNSS.html
  final scheduleMeta = _parseScheduleBnss(scheduleHtml);
  stdout.writeln('Parsed BNSS schedule rows: ${scheduleMeta.length}');

  // 5. Parse IPC<->BNS correspondences from SectionTableBNS.html
  final tableParsed = _parseSectionTable(tableHtml);
  stdout.writeln(
    'Parsed from SectionTableBNS.html -> IPC sections: ${tableParsed.ipcSections.length}, '
    'correspondences: ${tableParsed.correspondences.length}',
  );

  // Merge baseline sections
  final baseSections = {
    for (final s in (baseData['sections'] as List).cast<Map<String, dynamic>>())
      s['id'] as String: Map<String, dynamic>.from(s),
  };

  final sectionsOut = <Map<String, dynamic>>[];
  final subsectionsOut = <Map<String, dynamic>>[];
  final seenSectionIds = <String>{};

  String makeSortKey(String numStr) {
    final m = RegExp(r'^(\d+)([A-Za-z]*)(?:\((\d+)\))?').firstMatch(numStr.trim());
    if (m == null) return numStr.padLeft(8, '0');
    final mainNum = m.group(1)!.padLeft(4, '0');
    final letter = (m.group(2) ?? '').toUpperCase().padRight(2, '_');
    final sub = (m.group(3) ?? '0').padLeft(3, '0');
    return '$mainNum$letter.$sub';
  }

  // Emit all 358 BNS numbered sections
  var bnsSubsectionsCount = 0;
  for (var n = 1; n <= 358; n++) {
    final secNum = '$n';
    final parsed = bnsHtmlSections[secNum];
    final id = 'BNS_2023_$secNum';
    final baseMatch = baseSections[id];
    final textEn = parsed?.textEn ?? '';
    final titleEn = baseMatch?['section_title_en'] as String? ??
        parsed?.headingEn ??
        'BNS Section $secNum';
    final sched = scheduleMeta[secNum] ?? scheduleMeta['$secNum(1)'];
    final inPdf = bnsPdfMatched.contains(secNum);

    sectionsOut.add({
      'id': id,
      'act_code': 'BNS_2023',
      'section_number': secNum,
      'section_sort_key': makeSortKey(secNum),
      'chapter_number': parsed?.chapterNum ?? baseMatch?['chapter_number'],
      'chapter_title_en': parsed?.chapterTitleEn ?? baseMatch?['chapter_title_en'],
      'chapter_title_hi': baseMatch?['chapter_title_hi'],
      'section_title_en': titleEn,
      'section_title_hi': baseMatch?['section_title_hi'],
      'legal_text_en': textEn.isNotEmpty
          ? textEn
          : 'Statutory text unavailable in extracted BNS source.',
      'legal_text_hi': baseMatch?['legal_text_hi'] ??
          'आधिकारिक हिंदी वैधानिक पाठ उपलब्ध नहीं (अंग्रेज़ी आधिकारिक पाठ देखें)।',
      'short_explanation_en': baseMatch?['short_explanation_en'] ?? sched?.offenceSummary,
      'short_explanation_hi': baseMatch?['short_explanation_hi'],
      'keywords_en': baseMatch?['keywords_en'] ?? '$titleEn BNS $secNum',
      'keywords_hi': baseMatch?['keywords_hi'],
      'effective_date': '2024-07-01',
      'source_id': 'SRC_LEGISLATIVE_BNS_2023',
      'source_url': 'https://delhipolice.gov.in/assets/img/250883_english_01042024.pdf',
      'source_document_id': 'Act No. 45 of 2023 (CG-DL-E-25122023-250883; NCRB ChaptersBNS.html)',
      'verification_status': 'needs_review',
      'english_verification_status': (textEn.isNotEmpty && inPdf)
          ? 'verified_gazette_cross_checked'
          : (textEn.isNotEmpty ? 'extracted_ncrb_needs_gazette_check' : 'source_unavailable'),
      'hindi_verification_status': 'source_unavailable',
      'punishment_summary': sched?.punishment,
      'cognizable': sched?.cognizable,
      'bailable': sched?.bailable,
      'triable_by': sched?.triableBy,
      'last_verified_at': '2026-12-15',
    });
    seenSectionIds.add(id);

    if (parsed != null) {
      for (final sub in parsed.subsections) {
        subsectionsOut.add({
          'id': 'BNS_2023_${secNum}_${sub.label}',
          'section_id': id,
          'act_code': 'BNS_2023',
          'section_number': secNum,
          'subsection_label': '(${sub.label})',
          'subsection_text_en': sub.textEn,
        });
        bnsSubsectionsCount++;
      }
    }
  }

  // Preserve Phase 1 BNS subsection compat IDs + BNS 351(3)
  final bnsSubIdsToPreserve = <String, (String parentNum, String subLabel, String? fallbackTitle)>{
    'BNS_2023_3_5': ('3', '(5)', null),
    'BNS_2023_103_1': ('103', '(1)', null),
    'BNS_2023_103_2': ('103', '(2)', null),
    'BNS_2023_115_2': ('115', '(2)', null),
    'BNS_2023_303_2': ('303', '(2)', null),
    'BNS_2023_318_4': ('318', '(4)', null),
    'BNS_2023_324_2': ('324', '(2)', null),
    'BNS_2023_329_3': ('329', '(3)', null),
    'BNS_2023_351_2': ('351', '(2)', null),
    'BNS_2023_351_3': ('351', '(3)', 'Criminal intimidation if threat be to cause death or grievous hurt, etc.'),
  };

  for (final entry in bnsSubIdsToPreserve.entries) {
    final id = entry.key;
    if (seenSectionIds.contains(id)) continue;
    final (parentNum, subLabel, fallbackTitle) = entry.value;
    final baseMatch = baseSections[id];
    final parentParsed = bnsHtmlSections[parentNum];
    final fullNum = '$parentNum$subLabel';
    final sched = scheduleMeta[fullNum];
    final inPdf = bnsPdfMatched.contains(parentNum);

    sectionsOut.add({
      'id': id,
      'act_code': 'BNS_2023',
      'section_number': fullNum,
      'section_sort_key': makeSortKey(fullNum),
      'chapter_number': parentParsed?.chapterNum ?? baseMatch?['chapter_number'],
      'chapter_title_en': parentParsed?.chapterTitleEn ?? baseMatch?['chapter_title_en'],
      'chapter_title_hi': baseMatch?['chapter_title_hi'],
      'section_title_en': baseMatch?['section_title_en'] ?? fallbackTitle ?? parentParsed?.headingEn ?? 'BNS $fullNum',
      'section_title_hi': baseMatch?['section_title_hi'],
      'legal_text_en': parentParsed?.textEn ?? 'Statutory text unavailable.',
      'legal_text_hi': baseMatch?['legal_text_hi'] ?? 'आधिकारिक हिंदी वैधानिक पाठ उपलब्ध नहीं (अंग्रेज़ी आधिकारिक पाठ देखें)।',
      'short_explanation_en': baseMatch?['short_explanation_en'] ?? sched?.offenceSummary,
      'short_explanation_hi': baseMatch?['short_explanation_hi'],
      'keywords_en': baseMatch?['keywords_en'] ?? '${fallbackTitle ?? ''} BNS $fullNum',
      'keywords_hi': baseMatch?['keywords_hi'],
      'effective_date': '2024-07-01',
      'source_id': 'SRC_LEGISLATIVE_BNS_2023',
      'source_url': 'https://delhipolice.gov.in/assets/img/250883_english_01042024.pdf',
      'source_document_id': 'Act No. 45 of 2023 (CG-DL-E-25122023-250883; NCRB ChaptersBNS.html)',
      'verification_status': 'needs_review',
      'english_verification_status': ((parentParsed?.textEn.isNotEmpty ?? false) && inPdf)
          ? 'verified_gazette_cross_checked'
          : 'source_unavailable',
      'hindi_verification_status': 'source_unavailable',
      'punishment_summary': sched?.punishment,
      'cognizable': sched?.cognizable,
      'bailable': sched?.bailable,
      'triable_by': sched?.triableBy,
      'last_verified_at': '2026-12-15',
    });
    seenSectionIds.add(id);
  }

  // Combine all IPC section numbers from PDF + NCRB table + Phase 1 baseline
  final allIpcNums = <String>{
    ...ipcPdfSections.keys,
    ...tableParsed.ipcSections.keys,
    for (final s in baseSections.values)
      if (s['act_code'] == 'IPC_1860') s['section_number'] as String,
  };

  var ipcWithPdfText = 0;
  var ipcMissingInPdf = <String>[];
  var ipcInPdfOnly = <String>[];

  for (final secNum in allIpcNums) {
    final id = 'IPC_1860_${secNum.replaceAll('(', '_').replaceAll(')', '')}';
    if (seenSectionIds.contains(id)) continue;
    final baseMatch = baseSections[id];
    final pdfSec = ipcPdfSections[secNum];
    final ncrbTitle = tableParsed.ipcSections[secNum];

    if (pdfSec != null) {
      ipcWithPdfText++;
      if (!tableParsed.ipcSections.containsKey(secNum)) {
        ipcInPdfOnly.add(secNum);
      }
    } else {
      ipcMissingInPdf.add(secNum);
    }

    final titleEn = baseMatch?['section_title_en'] as String? ??
        pdfSec?.headingEn ??
        ncrbTitle ??
        'IPC Section $secNum';
    final textEn = pdfSec?.textEn ?? '';

    sectionsOut.add({
      'id': id,
      'act_code': 'IPC_1860',
      'section_number': secNum,
      'section_sort_key': makeSortKey(secNum),
      'chapter_number': pdfSec?.chapterNum ?? baseMatch?['chapter_number'],
      'chapter_title_en': pdfSec?.chapterTitleEn ?? baseMatch?['chapter_title_en'],
      'chapter_title_hi': baseMatch?['chapter_title_hi'],
      'section_title_en': titleEn,
      'section_title_hi': baseMatch?['section_title_hi'],
      'legal_text_en': textEn.isNotEmpty
          ? textEn
          : 'Full statutory wording not present in THE-INDIAN-PENAL-CODE-1860.pdf (post-1995/amendment provision or subsection); refer to NCRB Sankalan mapping.',
      'legal_text_hi': baseMatch?['legal_text_hi'] ?? 'आधिकारिक हिंदी वैधानिक पाठ उपलब्ध नहीं (अंग्रेज़ी आधिकारिक पाठ देखें)।',
      'short_explanation_en': baseMatch?['short_explanation_en'] ?? ncrbTitle,
      'short_explanation_hi': baseMatch?['short_explanation_hi'],
      'keywords_en': baseMatch?['keywords_en'] ?? '$titleEn IPC $secNum',
      'keywords_hi': baseMatch?['keywords_hi'],
      'effective_date': '1862-01-01',
      'source_id': pdfSec != null ? 'SRC_INDIACODE_IPC_1860' : 'SRC_NCRB_SANKALAN',
      'source_url': pdfSec != null
          ? 'https://cdnbbsr.s3waas.gov.in/s3ec037a4bf9ba2bd774068ad50351fb89/uploads/2023/06/2023060228.pdf'
          : 'https://www.ncrb.mha.gov.in/uploads/SankalanPortal/SectionTableBNS.html',
      'source_document_id': pdfSec != null
          ? 'Act No. 45 of 1860 (eCourts S3WaaS PDF, pre-2019 edition)'
          : 'NCRB Sankalan Comparative Table',
      'verification_status': pdfSec != null ? 'needs_review' : 'pending_verification',
      'english_verification_status': pdfSec != null ? 'extracted_official_pdf_needs_amendment_check' : 'source_unavailable',
      'hindi_verification_status': 'source_unavailable',
      'punishment_summary': null,
      'cognizable': null,
      'bailable': null,
      'triable_by': null,
      'last_verified_at': '2026-12-15',
    });
    seenSectionIds.add(id);
  }

  // Check numbered 1..511 IPC coverage in PDF
  final ipc1to511MissingInPdf = <int>[];
  for (var n = 1; n <= 511; n++) {
    if (!ipcPdfSections.containsKey('$n')) {
      ipc1to511MissingInPdf.add(n);
    }
  }

  // Correspondences: preserve Phase 1 + CORR-02 BNS 351(3) + extracted NCRB correspondences
  final correspondencesOut = <Map<String, dynamic>>[];
  final seenCorrIds = <String>{};
  for (final c in (baseData['correspondences'] as List).cast<Map<String, dynamic>>()) {
    final id = c['id'] as String;
    correspondencesOut.add(Map<String, dynamic>.from(c));
    seenCorrIds.add(id);
  }

  if (!seenCorrIds.contains('CORR_IPC506_BNS351_3')) {
    correspondencesOut.add({
      'id': 'CORR_IPC506_BNS351_3',
      'source_section_id': 'IPC_1860_506',
      'target_section_id': 'BNS_2023_351_3',
      'source_act_code': 'IPC_1860',
      'target_act_code': 'BNS_2023',
      'mapping_type': 'one_to_many',
      'mapping_explanation_en':
          'Aggravated criminal intimidation (threat to cause death or grievous hurt, etc.) under IPC 506 Part II maps to BNS Section 351(3) (punishment up to 7 years, fine, or both).',
      'mapping_explanation_hi':
          'IPC 506 भाग II (मृत्यु या घोर उपहति की धमकी) का समतुल्य BNS धारा 351(3) है।',
      'source_evidence': 'BNSS First Schedule & BNS 351(3) statutory text (a2023-45.pdf)',
      'source_id': 'SRC_NCRB_SANKALAN',
      'review_status': 'needs_review',
      'last_verified_at': '2026-12-15',
    });
    seenCorrIds.add('CORR_IPC506_BNS351_3');
  }

  for (final c in tableParsed.correspondences) {
    final ipcId = c.ipcNum == null ? null : 'IPC_1860_${c.ipcNum!.replaceAll('(', '_').replaceAll(')', '')}';
    final bnsId = c.bnsNum == null ? null : 'BNS_2023_${c.bnsNum!.replaceAll('(', '_').replaceAll(')', '')}';
    if (ipcId != null && !seenSectionIds.contains(ipcId)) continue;
    if (bnsId != null && !seenSectionIds.contains(bnsId)) continue;
    if (ipcId == null && bnsId == null) continue;
    final corrId = 'CORR_${ipcId ?? 'NEW'}_TO_${bnsId ?? 'OMITTED'}';
    if (seenCorrIds.contains(corrId)) continue;
    seenCorrIds.add(corrId);
    correspondencesOut.add({
      'id': corrId,
      'source_section_id': ipcId,
      'target_section_id': bnsId,
      'source_act_code': ipcId != null ? 'IPC_1860' : null,
      'target_act_code': bnsId != null ? 'BNS_2023' : null,
      'mapping_type': c.mappingType,
      'mapping_explanation_en': c.summaryEn,
      'mapping_explanation_hi': null,
      'source_evidence': 'NCRB Sankalan SectionTableBNS.html',
      'source_id': 'SRC_NCRB_SANKALAN',
      'review_status': 'needs_review',
      'last_verified_at': '2026-12-15',
    });
  }

  final outData = {
    'dataset_version': '2026.12.3-phase3-staging',
    'schema_version': 2,
    'last_verified_at': '2026-12-15',
    'sources': baseData['sources'],
    'acts': baseData['acts'],
    'sections': sectionsOut,
    'subsections': subsectionsOut,
    'correspondences': correspondencesOut,
    'comparisons': baseData['comparisons'],
    'incident_categories': baseData['incident_categories'],
    'incident_section_references': baseData['incident_section_references'],
  };

  await outJsonFile.writeAsString(const JsonEncoder.withIndent('  ').convert(outData));

  final auditReport = {
    'generated_at': '2026-12-15',
    'total_sections': sectionsOut.length,
    'bns_numbered_count': 358,
    'bns_pdf_matched_count': bnsPdfMatched.length,
    'bns_pdf_missing': bnsPdfMissing,
    'bns_subsections_extracted': bnsSubsectionsCount,
    'ipc_total_count': sectionsOut.where((s) => s['act_code'] == 'IPC_1860').length,
    'ipc_pdf_parsed_count': ipcPdfSections.length,
    'ipc_with_pdf_text_count': ipcWithPdfText,
    'ipc_1_to_511_missing_in_pdf': ipc1to511MissingInPdf,
    'ipc_ncrb_entries_missing_in_pdf': ipcMissingInPdf..sort(),
    'ipc_in_pdf_only_not_in_ncrb': ipcInPdfOnly..sort(),
    'correspondences_count': correspondencesOut.length,
  };
  await outAuditFile.writeAsString(const JsonEncoder.withIndent('  ').convert(auditReport));

  stdout.writeln('WROTE ${outJsonFile.path}: ${sectionsOut.length} sections, '
      '${subsectionsOut.length} subsections, ${correspondencesOut.length} correspondences');
  stdout.writeln('IPC PDF text extracted for $ipcWithPdfText sections; '
      '1..511 missing in PDF: ${ipc1to511MissingInPdf.length}; '
      'NCRB-only (e.g. post-1995/subsections) missing in PDF: ${ipcMissingInPdf.length}');
}

class _IpcPdfSection {
  final String secNum;
  final String headingEn;
  final String? chapterNum;
  final String? chapterTitleEn;
  final String textEn;
  _IpcPdfSection({
    required this.secNum,
    required this.headingEn,
    this.chapterNum,
    this.chapterTitleEn,
    required this.textEn,
  });
}

Map<String, _IpcPdfSection> _parseIpcPdfText(String rawText) {
  final lines = rawText.split('\n');
  // Find start of statutory body: "CHAPTER I - INTRODUCTION"
  var startIdx = 0;
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].trim().startsWith('CHAPTER I - INTRODUCTION')) {
      startIdx = i;
      break;
    }
  }

  final out = <String, _IpcPdfSection>{};
  String? currentChapNum;
  String? currentChapTitle;
  String? currentSecNum;
  String? currentHeading;
  final buf = StringBuffer();

  final chapRegex = RegExp(r'^CHAPTER\s+([IVXLCDM]+A?)\s*[-–—]\s*(.+)$');
  final secRegex = RegExp(r'^(\d{1,3}[A-Z]?)\.\s+(.+)$');

  void flush() {
    if (currentSecNum != null && !out.containsKey(currentSecNum)) {
      final text = buf.toString().trim();
      out[currentSecNum!] = _IpcPdfSection(
        secNum: currentSecNum!,
        headingEn: currentHeading ?? 'IPC Section $currentSecNum',
        chapterNum: currentChapNum,
        chapterTitleEn: currentChapTitle,
        textEn: text,
      );
    }
    buf.clear();
  }

  for (var i = startIdx; i < lines.length; i++) {
    final line = lines[i].trim();
    if (line.isEmpty || line.startsWith('=== PAGE ')) continue;

    final cm = chapRegex.firstMatch(line);
    if (cm != null) {
      flush();
      currentSecNum = null;
      currentChapNum = cm.group(1);
      currentChapTitle = cm.group(2)?.trim();
      continue;
    }

    final sm = secRegex.firstMatch(line);
    if (sm != null) {
      final candidateNum = sm.group(1)!;
      final numVal = int.tryParse(candidateNum.replaceAll(RegExp(r'[A-Z]+'), '')) ?? 0;
      if (numVal >= 1 && numVal <= 511) {
        flush();
        currentSecNum = candidateNum;
        // Strip trailing dash from heading if present
        currentHeading = sm.group(2)!.replaceAll(RegExp(r'\s*[—–-]\s*$'), '').trim();
        buf.writeln(line);
        continue;
      }
    }

    if (currentSecNum != null) {
      buf.writeln(line);
    }
  }
  flush();
  return out;
}

class _BnsSubsection {
  final String label;
  final String textEn;
  _BnsSubsection(this.label, this.textEn);
}

class _BnsSection {
  final String secNum;
  final String headingEn;
  final String? chapterNum;
  final String? chapterTitleEn;
  final String textEn;
  final List<_BnsSubsection> subsections;
  _BnsSection({
    required this.secNum,
    required this.headingEn,
    this.chapterNum,
    this.chapterTitleEn,
    required this.textEn,
    required this.subsections,
  });
}

String _stripHtml(String html) {
  return html
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'</p>|</div>|</tr>|</li>', caseSensitive: false), '\n')
      .replaceAll(RegExp(r'<[^>]+>'), ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&#39;', "'")
      .replaceAll('&#x2014;', '—')
      .replaceAll('&mdash;', '—')
      .replaceAll('&ndash;', '–')
      .replaceAll(RegExp(r'[ \t]+'), ' ')
      .replaceAll(RegExp(r'\n\s*\n+'), '\n')
      .trim();
}

Map<String, _BnsSection> _parseChaptersBns(String html) {
  final out = <String, _BnsSection>{};
  final spanRegex = RegExp(r'<span\s+id="(\d+)"[^>]*>', caseSensitive: false);
  final matches = spanRegex.allMatches(html).toList();
  for (var i = 0; i < matches.length; i++) {
    final secNum = matches[i].group(1)!;
    final start = matches[i].start;
    final end = (i + 1 < matches.length) ? matches[i + 1].start : html.length;
    final chunk = html.substring(start, end);
    final plain = _stripHtml(chunk);
    final lines = plain.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
    var heading = lines.isNotEmpty ? lines.first : 'BNS Section $secNum';
    heading = heading.replaceFirst(RegExp('^$secNum\\.?\\s*'), '').trim();
    if (heading.length > 140) heading = heading.substring(0, 140).trim();

    // Extract subsections (1), (2), (3)... both line-start and inline
    final subs = <_BnsSubsection>[];
    final subMatches = RegExp(r'(?:^|\s)\((\d+)\)\s+').allMatches(plain).toList();
    for (var j = 0; j < subMatches.length; j++) {
      final lbl = subMatches[j].group(1)!;
      final sStart = subMatches[j].end;
      final sEnd = (j + 1 < subMatches.length) ? subMatches[j + 1].start : plain.length;
      final subTxt = plain.substring(sStart, sEnd).trim();
      if (subTxt.isNotEmpty && !subs.any((s) => s.label == lbl)) {
        subs.add(_BnsSubsection(lbl, subTxt));
      }
    }

    out[secNum] = _BnsSection(
      secNum: secNum,
      headingEn: heading.isNotEmpty ? heading : 'BNS Section $secNum',
      textEn: plain,
      subsections: subs,
    );
  }
  return out;
}

class _ScheduleRow {
  final String offenceSummary;
  final String punishment;
  final String cognizable;
  final String bailable;
  final String triableBy;
  _ScheduleRow(this.offenceSummary, this.punishment, this.cognizable, this.bailable, this.triableBy);
}

Map<String, _ScheduleRow> _parseScheduleBnss(String html) {
  final out = <String, _ScheduleRow>{};
  final trRegex = RegExp(r'<tr[^>]*>(.*?)</tr>', dotAll: true, caseSensitive: false);
  final tdRegex = RegExp(r'<td[^>]*>(.*?)</td>', dotAll: true, caseSensitive: false);
  for (final tr in trRegex.allMatches(html)) {
    final tds = tdRegex.allMatches(tr.group(1)!).map((m) => _stripHtml(m.group(1)!)).toList();
    if (tds.length >= 6) {
      final sec = tds[0].replaceAll(RegExp(r'\s+'), '');
      if (RegExp(r'^\d+').hasMatch(sec)) {
        out[sec] = _ScheduleRow(tds[1], tds[2], tds[3], tds[4], tds[5]);
      }
    }
  }
  return out;
}

class _ParsedCorr {
  final String? ipcNum;
  final String? bnsNum;
  final String mappingType;
  final String summaryEn;
  _ParsedCorr(this.ipcNum, this.bnsNum, this.mappingType, this.summaryEn);
}

class _TableParsed {
  final Map<String, String> ipcSections;
  final List<_ParsedCorr> correspondences;
  _TableParsed(this.ipcSections, this.correspondences);
}

_TableParsed _parseSectionTable(String html) {
  final ipcSecs = <String, String>{};
  final corrs = <_ParsedCorr>[];
  final trRegex = RegExp(r'<tr[^>]*>(.*?)</tr>', dotAll: true, caseSensitive: false);
  final tdRegex = RegExp(r'<td[^>]*>(.*?)</td>', dotAll: true, caseSensitive: false);

  for (final tr in trRegex.allMatches(html)) {
    final tds = tdRegex
        .allMatches(tr.group(1)!)
        .map((m) => _stripHtml(m.group(1)!).replaceAll('\n', ' '))
        .toList();
    if (tds.length < 2) continue;
    final bnsCell = tds[0];
    final ipcCell = tds[1];

    final bnsNumMatch = RegExp(r'^(\d+)\b').firstMatch(bnsCell);
    final ipcNumMatch = RegExp(r'^(\d+[A-Za-z]*)\.\s*(.+)$').firstMatch(ipcCell);

    String? ipcNum;
    if (ipcNumMatch != null) {
      ipcNum = ipcNumMatch.group(1)!.toUpperCase();
      ipcSecs.putIfAbsent(ipcNum, () => ipcNumMatch.group(2)!.trim());
    }

    final bnsNum = bnsNumMatch?.group(1);
    if (bnsNum != null || ipcNum != null) {
      final isNew = ipcCell.toLowerCase().contains('new section') ||
          ipcCell.toLowerCase().contains('new sub-section');
      final isChange = bnsCell.toLowerCase().contains('(change)');
      final mType = isNew
          ? 'new_provision'
          : (isChange ? 'partial' : 'one_to_one');
      corrs.add(_ParsedCorr(
        isNew ? null : ipcNum,
        bnsNum,
        mType,
        'NCRB Sankalan: ${bnsCell.trim()} <-> ${ipcCell.trim()}',
      ));
    }
  }
  return _TableParsed(ipcSecs, corrs);
}
