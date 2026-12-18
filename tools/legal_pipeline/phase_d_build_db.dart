import 'dart:convert';
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart';

bool isCleanDevanagari(String text) {
  if (text.trim().isEmpty) return false;
  final deva = RegExp(r'[\u0900-\u097F]').allMatches(text).length;
  final latin = RegExp(r'[A-Za-z]').allMatches(text).length;
  final total = deva + latin;
  if (deva < 2 || total == 0) return false;
  return (deva / total) >= 0.70;
}

Future<void> main() async {
  final root = Directory.current.path;
  final srcDbFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_phase_c_staging.db');
  final outDbFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_phase_d_staging.db');
  final phaseDJsonFile = File('$root/tools/legal_pipeline/staging/phase_d_iea_bsa_en.json');
  final sitJsonFile = File('$root/tools/legal_pipeline/phase_d_evidence_situations.json');
  final batchDir = Directory('$root/tools/legal_pipeline/staging/ai_phase_d_batches');

  if (!await srcDbFile.exists() || !await phaseDJsonFile.exists() || !await sitJsonFile.exists()) {
    stderr.writeln('ERROR: Missing Phase C DB, phase_d_iea_bsa_en.json, or phase_d_evidence_situations.json');
    exit(1);
  }

  final phaseDData = jsonDecode(await phaseDJsonFile.readAsString()) as Map<String, dynamic>;
  final sitData = jsonDecode(await sitJsonFile.readAsString()) as Map<String, dynamic>;

  final bsaSections = (phaseDData['bsa_sections'] as List).cast<Map<String, dynamic>>();
  final ieaSections = (phaseDData['iea_sections'] as List).cast<Map<String, dynamic>>();
  final correspondences = (phaseDData['correspondences'] as List).cast<Map<String, dynamic>>();

  final hiById = <String, Map<String, dynamic>>{};
  for (var i = 1; i <= 6; i++) {
    final bNum = i.toString().padLeft(2, '0');
    final f = File('${batchDir.path}/batch_${bNum}_out.json');
    if (!await f.exists()) {
      stderr.writeln('WARNING: Missing batch_${bNum}_out.json');
      continue;
    }
    final list = (jsonDecode(await f.readAsString()) as List).cast<Map<String, dynamic>>();
    for (final item in list) {
      hiById[item['id'] as String] = item;
    }
  }

  await srcDbFile.copy(outDbFile.path);
  final db = sqlite3.open(outDbFile.path);

  try {
    final beforeSections = db.select('SELECT COUNT(*) FROM legal_sections;').first.values.first as int;
    final beforeCorr = db.select('SELECT COUNT(*) FROM section_correspondences;').first.values.first as int;
    final beforeCmp = db.select('SELECT COUNT(*) FROM legal_comparisons;').first.values.first as int;
    final beforeSit = db.select('SELECT COUNT(*) FROM incident_categories;').first.values.first as int;

    db.execute('BEGIN TRANSACTION;');

    // 1. Register Phase D official sources
    final srcStmt = db.prepare('''
      INSERT OR REPLACE INTO legal_sources (
        id, source_name, source_type, url, document_reference, published_date, retrieved_at, notes
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    ''');
    srcStmt.execute([
      'SRC_NCRB_SANKALAN_BSA',
      'NCRB Sankalan Portal — ChaptersBSA & SectionTableBSA (MHA)',
      'official_government_html',
      'https://www.ncrb.mha.gov.in/uploads/SankalanPortal/SectionTableBSA.html',
      'Act No. 47 of 2023 (BSA-IEA Comparative Table & Chapter Texts)',
      '2024-07-01',
      '2026-12-18',
      'ChaptersBSA SHA-256: 2B791914882DBC4740C38E8ECB71D199BD5375F10E05EE91739611D429C6F5ED; SectionTableBSA SHA-256: 245AA9BDEB3031C47A88BC7C64E859217CC3C1DA5599F418DEBF7122B055729D',
    ]);
    srcStmt.execute([
      'SRC_GOAPOLICE_IEA_1872',
      'The Indian Evidence Act, 1872 (Goa Police Archived Bare Act PDF, 112 pp.)',
      'official_government_pdf',
      'https://citizen.goapolice.gov.in',
      'Act No. 1 of 1872 (1872–1990s base text; IT Act 2000/2008 & CLA 2013 sections tracked)',
      '1872-03-15',
      '2026-12-18',
      'Text-layer PDF (164,590 chars)',
    ]);
    srcStmt.close();

    // Clean any pre-existing evidence records (idempotent)
    db.execute("DELETE FROM legal_comparisons WHERE correspondence_id IN (SELECT id FROM section_correspondences WHERE source_act_code = 'IEA_1872' OR target_act_code = 'BSA_2023');");
    db.execute("DELETE FROM section_correspondences WHERE source_act_code = 'IEA_1872' OR target_act_code = 'BSA_2023';");
    db.execute("DELETE FROM incident_section_references WHERE incident_id LIKE 'INC_EVD_%';");
    db.execute("DELETE FROM incident_categories WHERE id LIKE 'INC_EVD_%';");
    db.execute("DELETE FROM legal_sections WHERE act_code IN ('IEA_1872', 'BSA_2023');");

    // 2. Insert BSA_2023 and IEA_1872 sections
    final secStmt = db.prepare('''
      INSERT INTO legal_sections (
        id, act_code, section_number, section_sort_key, chapter_number, chapter_title_en, chapter_title_hi,
        section_title_en, section_title_hi, legal_text_en, legal_text_hi, short_explanation_en, short_explanation_hi,
        keywords_en, keywords_hi, effective_date, source_id, source_url, source_document_id, verification_status,
        english_verification_status, hindi_verification_status, mapping_verification_status, human_review_status,
        repeal_status, effective_from, effective_to, verification_notes, last_verified_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''');

    final secById = <String, Map<String, dynamic>>{};
    var hiAccepted = 0;
    var hiUnavailable = 0;

    void insertSection(Map<String, dynamic> s, {required bool isBsa}) {
      final id = s['id'] as String;
      final hi = hiById[id];
      final titleHi = (hi?['section_title_hi'] as String? ?? '').trim();
      final chapHi = (hi?['chapter_title_hi'] as String? ?? '').trim();
      final textHi = (hi?['legal_text_hi'] as String? ?? '').trim();
      final hasCleanHi = isCleanDevanagari(textHi) && isCleanDevanagari(titleHi);

      if (hasCleanHi) {
        hiAccepted++;
      } else {
        hiUnavailable++;
      }

      final enTitle = s['section_title_en'] as String;
      final enText = s['legal_text_en'] as String;
      final enVerStatus = s['english_verification_status'] as String;
      final shortEn = enText.length > 220 ? '${enText.substring(0, 217)}...' : enText;
      final shortHi = hasCleanHi
          ? (textHi.length > 220 ? '${textHi.substring(0, 217)}...' : textHi)
          : null;

      final enriched = <String, dynamic>{
        ...s,
        'section_title_hi': hasCleanHi ? titleHi : null,
        'chapter_title_hi': hasCleanHi && chapHi.isNotEmpty ? chapHi : null,
        'legal_text_hi': hasCleanHi ? textHi : null,
      };
      secById[id] = enriched;

      secStmt.execute([
        id,
        s['act_code'],
        s['section_number'],
        s['section_sort_key'],
        s['chapter_number'],
        s['chapter_title_en'],
        hasCleanHi && chapHi.isNotEmpty ? chapHi : null,
        enTitle,
        hasCleanHi ? titleHi : null,
        enText,
        hasCleanHi ? textHi : null,
        shortEn,
        shortHi,
        '${isBsa ? "BSA" : "IEA"} ${s['section_number']}, $enTitle',
        hasCleanHi ? '${isBsa ? "BSA" : "IEA"} धारा ${s['section_number']}, $titleHi' : null,
        isBsa ? '2024-07-01' : '1872-09-01',
        isBsa ? 'SRC_NCRB_SANKALAN_BSA' : 'SRC_GOAPOLICE_IEA_1872',
        isBsa
            ? 'https://www.ncrb.mha.gov.in/uploads/SankalanPortal/ChaptersBSA.html'
            : 'https://citizen.goapolice.gov.in',
        isBsa ? 'Act No. 47 of 2023' : 'Act No. 1 of 1872',
        'needs_review',
        enVerStatus,
        hasCleanHi ? 'unofficial_ai_translation_needs_review' : 'source_unavailable',
        'needs_review',
        'pending_human_review',
        isBsa ? 'active' : 'historical_replaced',
        isBsa ? '2024-07-01' : '1872-09-01',
        isBsa ? null : '2024-06-30',
        isBsa ? 'Extracted from NCRB Sankalan ChaptersBSA.html' : 'Extracted from Goa Police IEA 1872 Bare Act PDF',
        '2026-12-18',
      ]);
    }

    for (final s in bsaSections) {
      insertSection(s, isBsa: true);
    }
    for (final s in ieaSections) {
      insertSection(s, isBsa: false);
    }
    secStmt.close();

    // 3. Insert correspondences and structured comparisons
    final corrStmt = db.prepare('''
      INSERT OR REPLACE INTO section_correspondences (
        id, source_section_id, target_section_id, source_act_code, target_act_code,
        mapping_type, mapping_explanation_en, mapping_explanation_hi,
        source_evidence, source_id, review_status, last_verified_at,
        clause_comparison_status, procedural_verification_status, human_approval_status
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''');

    final cmpStmt = db.prepare('''
      INSERT OR REPLACE INTO legal_comparisons (
        id, correspondence_id,
        previous_provision_summary_en, previous_provision_summary_hi,
        new_provision_summary_en, new_provision_summary_hi,
        wording_changes_en, punishment_changes_en,
        important_exceptions_en, scope_changes_en,
        completeness_status, verification_status, source_id, last_verified_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''');

    for (final c in correspondences) {
      final cid = c['id'] as String;
      final srcId = c['source_section_id'] as String?;
      final dstId = c['target_section_id'] as String?;
      final mType = c['mapping_type'] as String;
      final srcSec = srcId != null ? secById[srcId] : null;
      final dstSec = dstId != null ? secById[dstId] : null;

      final srcLabel = srcSec != null ? 'IEA ${srcSec['section_number']}' : 'New in BSA';
      final dstLabel = dstSec != null ? 'BSA ${dstSec['section_number']}' : 'Omitted / Repealed in BSA';
      final srcTitleEn = srcSec?['section_title_en'] as String? ?? '';
      final dstTitleEn = dstSec?['section_title_en'] as String? ?? '';
      final srcTitleHi = srcSec?['section_title_hi'] as String? ?? srcTitleEn;
      final dstTitleHi = dstSec?['section_title_hi'] as String? ?? dstTitleEn;

      String expEn;
      String expHi;
      String diffEn;
      String diffHi;
      if (mType == 'new_provision') {
        expEn = 'New evidentiary provision introduced in $dstLabel ($dstTitleEn) with no standalone pre-existing IEA section.';
        expHi = '$dstLabel ($dstTitleHi) में नया साक्ष्य प्रावधान जोड़ा गया है, जिसका भारतीय साक्ष्य अधिनियम, 1872 में कोई पृथक पूर्ववर्ती समतुल्य नहीं था।';
        diffEn = 'Newly introduced in BSA 2023. Review full statutory conditions, electronic record rules, and Schedule requirements.';
        diffHi = 'BSA 2023 में नया जोड़ा गया। पूर्ण वैधानिक शर्तें, इलेक्ट्रॉनिक अभिलेख नियम और अनुसूची अपेक्षाएँ देखें।';
      } else if (mType == 'repealed_or_omitted') {
        expEn = '$srcLabel ($srcTitleEn) is omitted or repealed in BSA 2023; review historical applicability for pre-01/07/2024 proceedings.';
        expHi = '$srcLabel ($srcTitleHi) को BSA 2023 में विलोपित या निरसित किया गया है; 01/07/2024 से पूर्व की कार्यवाहियों के लिए ऐतिहासिक प्रयोज्यता देखें।';
        diffEn = 'Omitted/repealed in BSA 2023. Pending proceedings initiated before 01/07/2024 remain governed by savings provisions.';
        diffHi = 'BSA 2023 में विलोपित/निरसित। 01/07/2024 से पूर्व प्रारंभ हुई कार्यवाहियाँ व्यावृत्ति उपबंधों के अधीन बनी रहती हैं।';
      } else if (mType == 'partial' || mType == 'many_to_one' || mType == 'one_to_many') {
        expEn = 'NCRB Sankalan maps $dstLabel ($dstTitleEn) to $srcLabel ($srcTitleEn) with legislative or structural modifications.';
        expHi = 'NCRB संकलन तालिका के अनुसार $dstLabel ($dstTitleHi) का मिलान विधिक/संरचनात्मक परिवर्तनों सहित $srcLabel ($srcTitleHi) से है।';
        diffEn = 'Substantive or structural changes present (including electronic/digital record alignment, wording updates, or consolidated sections). Compare both full texts.';
        diffHi = 'सारवान या संरचनात्मक परिवर्तन विद्यमान हैं (इलेक्ट्रॉनिक/डिजिटल साक्ष्य एकीकरण, शब्दावली अद्यतन या समेकन सहित)। दोनों मूल पाठों की तुलना करें।';
      } else {
        expEn = 'NCRB Sankalan maps $dstLabel ($dstTitleEn) directly to $srcLabel ($srcTitleEn).';
        expHi = 'NCRB संकलन तालिका के अनुसार $dstLabel ($dstTitleHi) का सीधा मिलान $srcLabel ($srcTitleHi) से है।';
        diffEn = 'Substantially retained from $srcLabel into $dstLabel with updated Sanhita numbering and modernized terminology.';
        diffHi = '$srcLabel के मूल नियम को अद्यतन संहिता संख्या और आधुनिक शब्दावली के साथ $dstLabel में यथावत रखा गया है।';
      }

      corrStmt.execute([
        cid,
        srcId,
        dstId,
        'IEA_1872',
        'BSA_2023',
        mType,
        expEn,
        expHi,
        'NCRB Sankalan SectionTableBSA.html',
        'SRC_NCRB_SANKALAN_BSA',
        'needs_review',
        '2026-12-18',
        'summary_ready',
        'ncrb_table_aligned',
        'pending_legal_review',
      ]);

      final prevSumEn = srcSec != null ? 'IEA Section ${srcSec['section_number']}: $srcTitleEn' : 'No direct equivalent in IEA 1872.';
      final prevSumHi = srcSec != null ? 'IEA धारा ${srcSec['section_number']}: $srcTitleHi' : 'IEA 1872 में कोई सीधा समकक्ष नहीं।';
      final newSumEn = dstSec != null ? 'BSA Section ${dstSec['section_number']}: $dstTitleEn' : 'Omitted / no direct equivalent in BSA 2023.';
      final newSumHi = dstSec != null ? 'BSA धारा ${dstSec['section_number']}: $dstTitleHi' : 'BSA 2023 में लोप / कोई सीधा समकक्ष नहीं।';

      cmpStmt.execute([
        'cmp_$cid',
        cid,
        prevSumEn,
        prevSumHi,
        newSumEn,
        newSumHi,
        diffEn,
        diffHi,
        'Applies to inquiries, investigations, and trials from 01/07/2024 under BSA 2023 (pre-01/07/2024 proceedings continue under IEA 1872 savings, BSA s. 170).',
        'Mapping classification: $mType per NCRB Sankalan BSA-IEA Table.',
        'partial',
        'needs_review',
        'SRC_NCRB_SANKALAN_BSA',
        '2026-12-18',
      ]);
    }
    corrStmt.close();
    cmpStmt.close();

    // 4. Insert 18 Evidence situations
    final catStmt = db.prepare('''
      INSERT OR REPLACE INTO incident_categories (
        id, slug, title_en, title_hi, plain_description_en, plain_description_hi,
        key_elements_to_review_en, key_elements_to_review_hi, important_cautions_en, important_cautions_hi,
        display_order, verification_status, last_verified_at, law_domain
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''');
    final refStmt = db.prepare('''
      INSERT OR REPLACE INTO incident_section_references (
        id, incident_id, section_id, relevance_note_en, relevance_note_hi, is_primary, display_order
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
    ''');

    var sitSecCount = 0;
    final situations = (sitData['situations'] as List).cast<Map<String, dynamic>>();
    for (var sIdx = 0; sIdx < situations.length; sIdx++) {
      final sit = situations[sIdx];
      final sid = sit['id'] as String;
      final slug = sid.toLowerCase().replaceAll('_', '-');
      catStmt.execute([
        sid,
        slug,
        sit['incident_title_en'],
        sit['incident_title_hi'],
        sit['incident_description_en'],
        sit['incident_description_hi'],
        sit['key_elements_en'],
        sit['key_elements_hi'],
        'Informational evidentiary reference only; admissibility and weight of evidence are determined by the Court.',
        'केवल सूचनात्मक साक्ष्य संदर्भ; साक्ष्य की ग्राह्यता और मूल्य का निर्धारण न्यायालय द्वारा किया जाता है।',
        100 + sIdx + 1,
        'needs_review',
        '2026-12-18',
        'evidence',
      ]);
      final secIds = (sit['section_ids'] as List).cast<String>();
      for (var i = 0; i < secIds.length; i++) {
        final secId = secIds[i];
        if (!secById.containsKey(secId)) continue;
        final isBsa = secId.startsWith('BSA_');
        refStmt.execute([
          'ref_${sid}_$secId',
          sid,
          secId,
          isBsa ? 'Primary BSA 2023 evidentiary provision' : 'Corresponding historical IEA 1872 provision',
          isBsa ? 'BSA 2023 का प्रमुख साक्ष्य प्रावधान' : 'पूर्ववर्ती IEA 1872 का समकक्ष प्रावधान',
          isBsa ? 1 : 0,
          i + 1,
        ]);
        sitSecCount++;
      }
    }
    catStmt.close();
    refStmt.close();

    // 5. Rebuild FTS5 index and update dataset_meta
    db.execute("INSERT INTO legal_sections_fts(legal_sections_fts) VALUES('rebuild');");
    db.execute("INSERT INTO legal_sections_fts(legal_sections_fts) VALUES('integrity-check');");
    db.execute("INSERT OR REPLACE INTO dataset_meta (meta_key, meta_value) VALUES ('dataset_version', '2026.12.18-phaseD-iea-bsa-staging');");
    db.execute("INSERT OR REPLACE INTO dataset_meta (meta_key, meta_value) VALUES ('last_verified_at', '2026-12-18');");

    db.execute('COMMIT;');

    final afterSections = db.select('SELECT COUNT(*) FROM legal_sections;').first.values.first as int;
    final afterCorr = db.select('SELECT COUNT(*) FROM section_correspondences;').first.values.first as int;
    final afterCmp = db.select('SELECT COUNT(*) FROM legal_comparisons;').first.values.first as int;
    final afterSit = db.select('SELECT COUNT(*) FROM incident_categories;').first.values.first as int;
    final integrity = db.select('PRAGMA integrity_check;').first.values.first;
    final fkViolations = db.select('PRAGMA foreign_key_check;').length;
    final ftsEn = db.select("SELECT COUNT(*) FROM legal_sections_fts WHERE legal_sections_fts MATCH 'electronic';").first.values.first as int;
    final ftsHi = db.select("SELECT COUNT(*) FROM legal_sections_fts WHERE legal_sections_fts MATCH 'साक्ष्य';").first.values.first as int;

    final bytes = await outDbFile.readAsBytes();
    final sha = sha256.convert(bytes).toString().toUpperCase();

    print('=== PHASE D DATABASE BUILD & VALIDATION ===');
    print('Before: sections=$beforeSections, corr=$beforeCorr, cmp=$beforeCmp, situations=$beforeSit');
    print('After:  sections=$afterSections, corr=$afterCorr, cmp=$afterCmp, situations=$afterSit (evd_refs=$sitSecCount)');
    print('Phase D Hindi coverage: accepted=$hiAccepted, unavailable=$hiUnavailable');
    print('DB size: ${bytes.length} bytes | SHA-256: $sha');
    print('PRAGMA integrity_check: $integrity | FK violations: $fkViolations | FTS5("electronic")=$ftsEn | FTS5("साक्ष्य")=$ftsHi');
  } catch (e) {
    db.execute('ROLLBACK;');
    rethrow;
  } finally {
    db.dispose();
  }
}

