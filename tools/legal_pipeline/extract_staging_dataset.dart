import 'dart:convert';
import 'dart:io';

/// Deterministic Phase 2 Legal Dataset Extractor (Staging Only).
/// Reads:
/// - tools/legal_pipeline/data/legal_dataset.json (Phase 1 baseline)
/// - tools/legal_pipeline/raw/ChaptersBNS.html (NCRB BNS 2023 full text)
/// - tools/legal_pipeline/raw/SectionTableBNS.html (NCRB IPC<->BNS table)
/// - tools/legal_pipeline/raw/ScheduleBNSS.html (NCRB BNSS First Schedule)
/// Writes:
/// - tools/legal_pipeline/staging/legal_dataset_full.json
Future<void> main() async {
  final root = Directory.current.path;
  final baseFile = File('$root/tools/legal_pipeline/data/legal_dataset.json');
  final chaptersFile = File('$root/tools/legal_pipeline/raw/ChaptersBNS.html');
  final tableFile = File('$root/tools/legal_pipeline/raw/SectionTableBNS.html');
  final scheduleFile = File('$root/tools/legal_pipeline/raw/ScheduleBNSS.html');
  final outJsonFile = File('$root/tools/legal_pipeline/staging/legal_dataset_full.json');

  for (final f in [baseFile, chaptersFile, tableFile, scheduleFile]) {
    if (!await f.exists()) {
      stderr.writeln('ERROR: Missing required file: ${f.path}');
      exit(1);
    }
  }

  final baseData = jsonDecode(await baseFile.readAsString()) as Map<String, dynamic>;
  final chaptersHtml = await chaptersFile.readAsString();
  final tableHtml = await tableFile.readAsString();
  final scheduleHtml = await scheduleFile.readAsString();

  // 1. Parse BNS 2023 Chapters & Sections (1..358) from ChaptersBNS.html
  final bnsParsed = _parseChaptersBns(chaptersHtml);
  stdout.writeln('Parsed BNS sections from ChaptersBNS.html: ${bnsParsed.length}');

  // 2. Parse BNSS First Schedule from ScheduleBNSS.html
  final scheduleMeta = _parseScheduleBnss(scheduleHtml);
  stdout.writeln('Parsed BNSS schedule rows: ${scheduleMeta.length}');

  // 3. Parse IPC sections & correspondences from SectionTableBNS.html
  final tableParsed = _parseSectionTable(tableHtml);
  stdout.writeln(
    'Parsed from SectionTableBNS.html -> IPC sections: ${tableParsed.ipcSections.length}, '
    'correspondences: ${tableParsed.correspondences.length}',
  );

  // 4. Merge with Phase 1 baseline (preserving all 18 IDs, Hindi labels, incidents, sources)
  final baseSections = {
    for (final s in (baseData['sections'] as List).cast<Map<String, dynamic>>())
      s['id'] as String: Map<String, dynamic>.from(s),
  };

  final sectionsOut = <Map<String, dynamic>>[];
  final subsectionsOut = <Map<String, dynamic>>[];
  final seenSectionIds = <String>{};

  // Helper to build sort key
  String makeSortKey(String numStr) {
    final m = RegExp(r'^(\d+)([A-Za-z]*)(?:\((\d+)\))?').firstMatch(numStr.trim());
    if (m == null) return numStr.padLeft(8, '0');
    final mainNum = m.group(1)!.padLeft(4, '0');
    final letter = (m.group(2) ?? '').toUpperCase().padRight(2, '_');
    final sub = (m.group(3) ?? '0').padLeft(3, '0');
    return '$mainNum$letter.$sub';
  }

  // First, emit all 358 BNS numbered sections
  for (var n = 1; n <= 358; n++) {
    final secNum = '$n';
    final parsed = bnsParsed[secNum];
    final id = 'BNS_2023_$secNum';
    final baseMatch = baseSections[id];
    final textEn = parsed?.textEn ?? '';
    final titleEn = baseMatch?['section_title_en'] as String? ??
        parsed?.headingEn ??
        'BNS Section $secNum';
    final sched = scheduleMeta[secNum] ?? scheduleMeta['$secNum(1)'];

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
          : 'Statutory text pending cross-check from India Code BNS PDF.',
      'legal_text_hi': baseMatch?['legal_text_hi'] ??
          'आधिकारिक हिंदी वैधानिक पाठ उपलब्ध नहीं (अंग्रेज़ी आधिकारिक पाठ देखें)।',
      'short_explanation_en': baseMatch?['short_explanation_en'] ?? sched?.offenceSummary,
      'short_explanation_hi': baseMatch?['short_explanation_hi'],
      'keywords_en': baseMatch?['keywords_en'] ?? '$titleEn BNS $secNum',
      'keywords_hi': baseMatch?['keywords_hi'],
      'effective_date': '2024-07-01',
      'source_id': 'SRC_NCRB_SANKALAN',
      'source_url': 'https://www.ncrb.mha.gov.in/uploads/SankalanPortal/ChaptersBNS.html',
      'source_document_id': 'Act No. 45 of 2023 (NCRB Sankalan)',
      'verification_status': 'needs_review',
      'english_verification_status': textEn.isNotEmpty ? 'extracted_ncrb_needs_gazette_check' : 'source_unavailable',
      'hindi_verification_status': 'source_unavailable',
      'punishment_summary': sched?.punishment,
      'cognizable': sched?.cognizable,
      'bailable': sched?.bailable,
      'triable_by': sched?.triableBy,
      'last_verified_at': '2026-12-15',
    });
    seenSectionIds.add(id);

    // Extract subsections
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
      }
    }
  }

  // Ensure all Phase 1 BNS subsection records + BNS 351(3) exist as section entries for backward-compatible IDs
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
    final parentParsed = bnsParsed[parentNum];
    final fullNum = '$parentNum$subLabel';
    final sched = scheduleMeta[fullNum];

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
      'legal_text_en': parentParsed?.textEn ?? 'Statutory text pending cross-check.',
      'legal_text_hi': baseMatch?['legal_text_hi'] ?? 'आधिकारिक हिंदी वैधानिक पाठ उपलब्ध नहीं (अंग्रेज़ी आधिकारिक पाठ देखें)।',
      'short_explanation_en': baseMatch?['short_explanation_en'] ?? sched?.offenceSummary,
      'short_explanation_hi': baseMatch?['short_explanation_hi'],
      'keywords_en': baseMatch?['keywords_en'] ?? '${fallbackTitle ?? ''} BNS $fullNum',
      'keywords_hi': baseMatch?['keywords_hi'],
      'effective_date': '2024-07-01',
      'source_id': 'SRC_NCRB_SANKALAN',
      'source_url': 'https://www.ncrb.mha.gov.in/uploads/SankalanPortal/ChaptersBNS.html',
      'source_document_id': 'Act No. 45 of 2023 (NCRB Sankalan)',
      'verification_status': 'needs_review',
      'english_verification_status': (parentParsed?.textEn.isNotEmpty ?? false)
          ? 'extracted_ncrb_needs_gazette_check'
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

  // Emit all IPC 1860 sections extracted from SectionTableBNS.html + Phase 1 IPC sections
  final allIpcNums = <String, String>{};
  for (final e in tableParsed.ipcSections.entries) {
    allIpcNums[e.key] = e.value;
  }
  for (final s in baseSections.values) {
    if (s['act_code'] == 'IPC_1860') {
      allIpcNums.putIfAbsent(s['section_number'] as String, () => s['section_title_en'] as String);
    }
  }

  for (final entry in allIpcNums.entries) {
    final secNum = entry.key;
    final id = 'IPC_1860_${secNum.replaceAll('(', '_').replaceAll(')', '')}';
    if (seenSectionIds.contains(id)) continue;
    final baseMatch = baseSections[id];

    sectionsOut.add({
      'id': id,
      'act_code': 'IPC_1860',
      'section_number': secNum,
      'section_sort_key': makeSortKey(secNum),
      'chapter_number': baseMatch?['chapter_number'],
      'chapter_title_en': baseMatch?['chapter_title_en'],
      'chapter_title_hi': baseMatch?['chapter_title_hi'],
      'section_title_en': baseMatch?['section_title_en'] ?? entry.value,
      'section_title_hi': baseMatch?['section_title_hi'],
      'legal_text_en': 'Official full IPC 1860 statutory text pending manual import from India Code PDF (indiacode.nic.in TLS handshake blocked).',
      'legal_text_hi': baseMatch?['legal_text_hi'] ?? 'आधिकारिक हिंदी वैधानिक पाठ उपलब्ध नहीं।',
      'short_explanation_en': baseMatch?['short_explanation_en'],
      'short_explanation_hi': baseMatch?['short_explanation_hi'],
      'keywords_en': baseMatch?['keywords_en'] ?? '${entry.value} IPC $secNum',
      'keywords_hi': baseMatch?['keywords_hi'],
      'effective_date': '1862-01-01',
      'source_id': 'SRC_NCRB_SANKALAN',
      'source_url': 'https://www.ncrb.mha.gov.in/uploads/SankalanPortal/SectionTableBNS.html',
      'source_document_id': 'Act No. 45 of 1860 (via NCRB Sankalan Table)',
      'verification_status': 'pending_verification',
      'english_verification_status': 'source_unavailable',
      'hindi_verification_status': 'source_unavailable',
      'last_verified_at': '2026-12-15',
    });
    seenSectionIds.add(id);
  }

  // Merge correspondences: keep Phase 1 correspondences (upgrading CORR_IPC506 to include BNS 351(3) in staging)
  final correspondencesOut = <Map<String, dynamic>>[];
  final seenCorrKeys = <String>{};

  for (final c in (baseData['correspondences'] as List).cast<Map<String, dynamic>>()) {
    final copy = Map<String, dynamic>.from(c);
    if (copy['id'] == 'CORR_IPC506_BNS351_2') {
      copy['mapping_type'] = 'one_to_many';
      copy['mapping_explanation_en'] =
          'IPC Section 506 Part I (simple criminal intimidation, up to 2 years) corresponds to BNS 351(2), while IPC 506 Part II (threat of death, grievous hurt, or destruction of property by fire, up to 7 years) corresponds to BNS 351(3).';
    }
    correspondencesOut.add(copy);
    seenCorrKeys.add('${copy['source_section_id']}->${copy['target_section_id']}');
  }

  // Add CORR_IPC506_BNS351_3 (CORR-02)
  if (!seenCorrKeys.contains('IPC_1860_506->BNS_2023_351_3')) {
    correspondencesOut.add({
      'id': 'CORR_IPC506_BNS351_3',
      'source_section_id': 'IPC_1860_506',
      'target_section_id': 'BNS_2023_351_3',
      'source_act_code': 'IPC_1860',
      'target_act_code': 'BNS_2023',
      'mapping_type': 'one_to_many',
      'mapping_explanation_en':
          'IPC Section 506 Part II (aggravated threat to cause death, grievous hurt, or fire, up to 7 years) corresponds to BNS Section 351(3).',
      'mapping_explanation_hi':
          'IPC धारा 506 भाग II (मृत्यु, घोर उपहति या आग से संपत्ति नष्ट करने की धमकी) BNS धारा 351(3) से संबंधित है।',
      'source_evidence': 'NCRB Sankalan SectionTableBNS.html & ScheduleBNSS.html',
      'source_id': 'SRC_NCRB_SANKALAN',
      'review_status': 'needs_review',
      'last_verified_at': '2026-12-15',
    });
    seenCorrKeys.add('IPC_1860_506->BNS_2023_351_3');
  }

  // Add extracted NCRB correspondences where both or target section exists in sectionsOut
  for (final nc in tableParsed.correspondences) {
    final srcId = nc.ipcNum != null
        ? 'IPC_1860_${nc.ipcNum!.replaceAll('(', '_').replaceAll(')', '')}'
        : null;
    final tgtId = nc.bnsNum != null ? 'BNS_2023_${nc.bnsNum}' : null;
    if (srcId != null && !seenSectionIds.contains(srcId)) continue;
    if (tgtId != null && !seenSectionIds.contains(tgtId)) continue;
    if (srcId == null && tgtId == null) continue;
    final key = '$srcId->$tgtId';
    if (seenCorrKeys.contains(key)) continue;
    seenCorrKeys.add(key);

    correspondencesOut.add({
      'id': 'CORR_${srcId ?? 'NEW'}_${tgtId ?? 'OMIT'}',
      'source_section_id': srcId,
      'target_section_id': tgtId,
      'source_act_code': 'IPC_1860',
      'target_act_code': 'BNS_2023',
      'mapping_type': nc.mappingType,
      'mapping_explanation_en': nc.explanation,
      'mapping_explanation_hi': null,
      'source_evidence': 'NCRB Sankalan SectionTableBNS.html',
      'source_id': 'SRC_NCRB_SANKALAN',
      'review_status': 'needs_review',
      'last_verified_at': '2026-12-15',
    });
  }

  final outData = <String, dynamic>{
    'dataset_version': '2026.12.2-staging',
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

  await outJsonFile.parent.create(recursive: true);
  await outJsonFile.writeAsString(const JsonEncoder.withIndent('  ').convert(outData));
  stdout.writeln(
    'WROTE ${outJsonFile.path}: ${sectionsOut.length} sections, '
    '${subsectionsOut.length} subsections, ${correspondencesOut.length} correspondences',
  );
}

class _SubSec {
  _SubSec(this.label, this.textEn);
  final String label;
  final String textEn;
}

class _BnsSec {
  _BnsSec({
    required this.numStr,
    required this.headingEn,
    required this.textEn,
    required this.subsections,
    this.chapterNum,
    this.chapterTitleEn,
  });
  final String numStr;
  final String headingEn;
  final String textEn;
  final List<_SubSec> subsections;
  final String? chapterNum;
  final String? chapterTitleEn;
}

class _SchedEntry {
  _SchedEntry(this.offenceSummary, this.punishment, this.cognizable, this.bailable, this.triableBy);
  final String offenceSummary;
  final String punishment;
  final String cognizable;
  final String bailable;
  final String triableBy;
}

class _TableCorr {
  _TableCorr(this.ipcNum, this.bnsNum, this.mappingType, this.explanation);
  final String? ipcNum;
  final String? bnsNum;
  final String mappingType;
  final String explanation;
}

class _TableResult {
  _TableResult(this.ipcSections, this.correspondences);
  final Map<String, String> ipcSections;
  final List<_TableCorr> correspondences;
}

String _cleanHtml(String html) {
  var s = html.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
  s = s.replaceAll(RegExp(r'</p>|</div>|</tr>', caseSensitive: false), '\n');
  s = s.replaceAll(RegExp(r'<[^>]+>'), ' ');
  s = s
      .replaceAll('&#160;', ' ')
      .replaceAll('&nbsp;', ' ')
      .replaceAll('&ndash;', '–')
      .replaceAll('&mdash;', '—')
      .replaceAll('&ldquo;', '"')
      .replaceAll('&rdquo;', '"')
      .replaceAll('&lsquo;', "'")
      .replaceAll('&rsquo;', "'")
      .replaceAll('&#34;', '"')
      .replaceAll('&amp;', '&')
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>');
  s = s.replaceAll(RegExp(r'[ \t]+'), ' ');
  s = s.replaceAll(RegExp(r'\n\s*\n+'), '\n');
  return s.trim();
}

Map<String, _BnsSec> _parseChaptersBns(String html) {
  final result = <String, _BnsSec>{};
  final spanRegex = RegExp(r'<span\s+id="(\d+)"[^>]*>(.*?)</span>\s*(?=<span\s+id=|<p\s+style="[^"]*text-align:\s*center|$)', dotAll: true);
  // Simpler & safer: split on <span id="N">
  final markerRegex = RegExp(r'<span\s+id="(\d+)"[^>]*>');
  final matches = markerRegex.allMatches(html).toList();

  for (var i = 0; i < matches.length; i++) {
    final secNum = matches[i].group(1)!;
    final start = matches[i].end;
    final end = i + 1 < matches.length ? matches[i + 1].start : html.length;
    var chunk = html.substring(start, end);
    // Trim before next chapter header if present
    final chapIdx = chunk.indexOf('CHAPTER ');
    if (chapIdx > 0) chunk = chunk.substring(0, chapIdx);
    final text = _cleanHtml(chunk);
    if (text.isEmpty) continue;

    // Look backward up to 400 chars for bold section heading
    final preStart = (matches[i].start - 350).clamp(0, matches[i].start);
    final preText = _cleanHtml(html.substring(preStart, matches[i].start));
    final preLines = preText.split('\n').where((l) => l.trim().isNotEmpty).toList();
    final heading = preLines.isNotEmpty ? preLines.last.trim() : 'BNS Section $secNum';

    final subs = <_SubSec>[];
    for (final m in RegExp(r'(?:^|\n|\d+\.\s+)\((\d+)\)\s+([^\n]+)').allMatches(text)) {
      subs.add(_SubSec(m.group(1)!, m.group(2)!.trim()));
    }

    result[secNum] = _BnsSec(
      numStr: secNum,
      headingEn: heading.length > 140 ? 'BNS Section $secNum' : heading,
      textEn: text,
      subsections: subs,
    );
  }
  return result;
}

Map<String, _SchedEntry> _parseScheduleBnss(String html) {
  final out = <String, _SchedEntry>{};
  for (final m in RegExp(r'<tr[^>]*>(.*?)</tr>', dotAll: true).allMatches(html)) {
    final tds = RegExp(r'<td[^>]*>(.*?)</td>', dotAll: true)
        .allMatches(m.group(1)!)
        .map((e) => _cleanHtml(e.group(1)!).replaceAll('\n', ' '))
        .toList();
    if (tds.length >= 6) {
      final sec = tds[0].replaceAll(RegExp(r'\s+'), '');
      if (RegExp(r'^\d+(?:\(\d+\))?$').hasMatch(sec)) {
        out[sec] = _SchedEntry(tds[1], tds[2], tds[3], tds[4], tds[5]);
      }
    }
  }
  return out;
}

_TableResult _parseSectionTable(String html) {
  final ipcSections = <String, String>{};
  final corrs = <_TableCorr>[];

  for (final m in RegExp(r'<tr[^>]*>(.*?)</tr>', dotAll: true).allMatches(html)) {
    final tds = RegExp(r'<td[^>]*>(.*?)</td>', dotAll: true)
        .allMatches(m.group(1)!)
        .map((e) => _cleanHtml(e.group(1)!).replaceAll('\n', ' '))
        .toList();
    if (tds.length < 2) continue;
    final bnsCell = tds[0];
    final ipcCell = tds[1];

    final bnsNumMatch = RegExp(r'^(\d+)\b').firstMatch(bnsCell);
    final ipcNumMatch = RegExp(r'^(\d+[A-Za-z]*)\.\s*(.+)$').firstMatch(ipcCell);

    String? ipcNum;
    if (ipcNumMatch != null) {
      ipcNum = ipcNumMatch.group(1)!.toUpperCase();
      ipcSections.putIfAbsent(ipcNum, () => ipcNumMatch.group(2)!.trim());
    }

    final bnsNum = bnsNumMatch?.group(1);
    if (bnsNum != null || ipcNum != null) {
      final isNew = ipcCell.toLowerCase().contains('new section') ||
          ipcCell.toLowerCase().contains('new sub-section');
      final isChange = bnsCell.toLowerCase().contains('(change)');
      final mType = isNew
          ? 'new_provision'
          : (isChange ? 'partial' : 'one_to_one');
      corrs.add(_TableCorr(
        isNew ? null : ipcNum,
        bnsNum,
        mType,
        'NCRB Sankalan: ${bnsCell.trim()} <-> ${ipcCell.trim()}',
      ));
    }
  }
  return _TableResult(ipcSections, corrs);
}
