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
  final srcDbFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_phase_b_staging.db');
  final outDbFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_phase_c_staging.db');
  final phaseCJsonFile = File('$root/tools/legal_pipeline/staging/phase_c_crpc_bnss_en.json');
  final sitJsonFile = File('$root/tools/legal_pipeline/phase_c_procedure_situations.json');
  final batchDir = Directory('$root/tools/legal_pipeline/staging/ai_phase_c_batches');

  if (!await srcDbFile.exists() || !await phaseCJsonFile.exists() || !await sitJsonFile.exists()) {
    stderr.writeln('ERROR: Missing Phase B DB, phase_c_crpc_bnss_en.json, or phase_c_procedure_situations.json');
    exit(1);
  }

  final phaseCData = jsonDecode(await phaseCJsonFile.readAsString()) as Map<String, dynamic>;
  final sitData = jsonDecode(await sitJsonFile.readAsString()) as Map<String, dynamic>;

  final bnssSections = (phaseCData['bnss_sections'] as List).cast<Map<String, dynamic>>();
  final crpcSections = (phaseCData['crpc_sections'] as List).cast<Map<String, dynamic>>();
  final correspondences = (phaseCData['correspondences'] as List).cast<Map<String, dynamic>>();

  // Load all 17 Hindi batches (preserving 1..16 + batch 17 reconciled additions)
  final hiById = <String, Map<String, dynamic>>{};
  for (var i = 1; i <= 17; i++) {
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

    // 1. Register Phase C official sources
    final srcStmt = db.prepare('''
      INSERT OR REPLACE INTO legal_sources (
        id, source_name, source_type, url, document_reference, published_date, retrieved_at, notes
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    ''');
    srcStmt.execute([
      'SRC_NCRB_SANKALAN_BNSS',
      'NCRB Sankalan Portal — ChaptersBNSS & SectionTableBNSS (MHA)',
      'official_government_html',
      'https://www.ncrb.mha.gov.in/uploads/SankalanPortal/SectionTableBNSS.html',
      'Act No. 46 of 2023 (BNSS-CrPC Comparative Table & Chapter Texts)',
      '2024-07-01',
      '2026-12-18',
      'ChaptersBNSS SHA-256: 36A3128371AF4A6152FDF002203B9A4A71608217EBB6B2E68FFD6803CB0D093B; SectionTableBNSS SHA-256: 1572F399C778BA034DA4679008F7A8B1018094C47C41AF802ECA7B7F54BEF2F8',
    ]);
    srcStmt.execute([
      'SRC_ECOURTS_CRPC_1973',
      'The Code of Criminal Procedure, 1973 (eCourts S3WaaS PDF, 368 pp.)',
      'official_judiciary_hosted_pdf',
      'https://cdnbbsr.s3waas.gov.in/s3ec045421e013565f7f1afa0cfe8ad87a/uploads/2023/12/2023123159.pdf',
      'Act No. 2 of 1974',
      '1974-01-25',
      '2026-12-18',
      'SHA-256: 391AA2B4881A8E6C33E24445E230B4BA6B0DB78D8D99A8399A1A60A1713EAF48',
    ]);
    srcStmt.close();

    // Remove any pre-existing procedure records cleanly (idempotent)
    db.execute("DELETE FROM legal_comparisons WHERE correspondence_id IN (SELECT id FROM section_correspondences WHERE source_act_code = 'CRPC_1973' OR target_act_code = 'BNSS_2023');");
    db.execute("DELETE FROM section_correspondences WHERE source_act_code = 'CRPC_1973' OR target_act_code = 'BNSS_2023';");
    db.execute("DELETE FROM incident_section_references WHERE incident_id IN (SELECT id FROM incident_categories WHERE law_domain = 'procedure');");
    db.execute("DELETE FROM incident_categories WHERE law_domain = 'procedure';");
    db.execute("DELETE FROM legal_sections WHERE act_code IN ('CRPC_1973', 'BNSS_2023');");

    // 2. Insert BNSS & CrPC sections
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
    int hiAccepted = 0;
    int hiUnavailable = 0;

    void insertSections(List<Map<String, dynamic>> list, bool isBnss) {
      for (final s in list) {
        final id = s['id'] as String;
        final hi = hiById[id];
        String? titleHi;
        String? textHi;
        String hiStatus = 'source_unavailable';

        if (hi != null) {
          final candTitle = (hi['section_title_hi'] as String? ?? '').trim();
          final candText = (hi['legal_text_hi'] as String? ?? '').trim();
          if (isCleanDevanagari(candTitle) && isCleanDevanagari(candText)) {
            titleHi = candTitle;
            textHi = candText;
            hiStatus = 'unofficial_ai_translation_needs_review';
            hiAccepted++;
          } else {
            hiUnavailable++;
          }
        } else {
          hiUnavailable++;
        }

        final titleEn = s['section_title_en'] as String;
        final bodyEn = s['legal_text_en'] as String;
        final shortEn = bodyEn.length > 220 ? '${bodyEn.substring(0, 217)}...' : bodyEn;
        final shortHi = textHi != null
            ? (textHi.length > 220 ? '${textHi.substring(0, 217)}...' : textHi)
            : null;

        final rowMap = <String, dynamic>{
          ...s,
          'section_title_hi': titleHi,
          'legal_text_hi': textHi,
        };
        secById[id] = rowMap;

        secStmt.execute([
          id,
          s['act_code'],
          s['section_number'],
          s['section_sort_key'],
          s['chapter_number'],
          s['chapter_title_en'],
          null,
          titleEn,
          titleHi,
          bodyEn,
          textHi,
          shortEn,
          shortHi,
          '${isBnss ? "BNSS" : "CrPC"} ${s['section_number']}, $titleEn',
          titleHi != null ? '${isBnss ? "BNSS" : "CrPC"} धारा ${s['section_number']}, $titleHi' : null,
          isBnss ? '2024-07-01' : '1974-04-01',
          isBnss ? 'SRC_NCRB_SANKALAN_BNSS' : 'SRC_ECOURTS_CRPC_1973',
          isBnss
              ? 'https://www.ncrb.mha.gov.in/uploads/SankalanPortal/ChaptersBNSS.html'
              : 'https://cdnbbsr.s3waas.gov.in/s3ec045421e013565f7f1afa0cfe8ad87a/uploads/2023/12/2023123159.pdf',
          isBnss ? 'Act No. 46 of 2023' : 'Act No. 2 of 1974',
          'needs_review',
          s['english_verification_status'],
          hiStatus,
          'needs_review',
          'pending_human_review',
          isBnss ? 'active' : 'historical_replaced',
          isBnss ? '2024-07-01' : '1974-04-01',
          isBnss ? null : '2024-06-30',
          isBnss
              ? 'Commenced on 01/07/2024 via MHA S.O. 848(E) (excluding BNS s. 106(2) schedule entry).'
              : 'Replaced by BNSS 2023 on 01/07/2024; saved for pre-01/07/2024 pending proceedings under BNSS s. 531.',
          '2026-12-18',
        ]);
      }
    }

    insertSections(bnssSections, true);
    insertSections(crpcSections, false);
    secStmt.close();

    // 3. Insert CrPC-BNSS correspondences & bilingual comparisons
    final corrStmt = db.prepare('''
      INSERT INTO section_correspondences (
        id, source_section_id, target_section_id, source_act_code, target_act_code, mapping_type,
        mapping_explanation_en, mapping_explanation_hi, source_evidence, source_id, review_status,
        mapping_confidence, source_text_verification_status, clause_comparison_status, procedural_verification_status,
        source_cross_check_status, automated_verification_status, verification_notes, human_approval_status, last_verified_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''');

    final cmpStmt = db.prepare('''
      INSERT INTO legal_comparisons (
        id, correspondence_id, previous_provision_summary_en, previous_provision_summary_hi,
        new_provision_summary_en, new_provision_summary_hi, wording_changes_en, punishment_changes_en,
        important_exceptions_en, scope_changes_en, completeness_status, verification_status, source_id, last_verified_at
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''');

    // Curated procedural highlights for key BNSS shifts
    final keyHighlights = <String, ({String en, String hi, String timelines})>{
      'BNSS_2023_35': (
        en: 'Consolidates CrPC s. 41 & 41A; requires DSP permission before arresting infirm/60+ persons in offences punishable < 3 years.',
        hi: 'CrPC धारा 41 और 41A को समेकित करता है; 3 वर्ष से कम सजा वाले अपराधों में 60+ या अशक्त व्यक्ति की गिरफ्तारी हेतु DSP अनुमति आवश्यक।',
        timelines: 'Notice of appearance within 2 weeks (extendable by SP).',
      ),
      'BNSS_2023_43': (
        en: 'Authorizes handcuffing in specified heinous/habitual/escape-risk categories; special safeguards for women.',
        hi: 'गंभीर/आदतन अपराधियों या भागने के जोखिम वाले मामलों में हथकड़ी का प्रावधान; महिलाओं हेतु विशेष सुरक्षा।',
        timelines: 'Production before Magistrate within 24 hours (BNSS s. 58).',
      ),
      'BNSS_2023_105': (
        en: 'Mandates audio-video recording of search and seizure through electronic device and forwarding without delay to Magistrate.',
        hi: 'तलाशी व जब्ती की इलेक्ट्रॉनिक माध्यम से ऑडियो-वीडियो रिकॉर्डिंग तथा मजिस्ट्रेट को अविलंब प्रेषण अनिवार्य।',
        timelines: 'Recording forwarded without delay (48 hours for diary/seizure steps).',
      ),
      'BNSS_2023_173': (
        en: 'Introduces Zero FIR, electronic FIR (signed within 3 days), and 14-day preliminary enquiry with DSP permission for 3 to <7 year offences.',
        hi: 'जीरो FIR, ई-FIR (3 दिन में हस्ताक्षर अनिवार्य) तथा 3 से <7 वर्ष सजा वाले अपराधों में DSP अनुमति से 14 दिन की प्रारंभिक जांच।',
        timelines: 'e-FIR signature: 3 days; Preliminary enquiry: 14 days.',
      ),
      'BNSS_2023_176': (
        en: 'Mandates forensic expert visit and videography at crime scene for all offences punishable with 7 years or more.',
        hi: '7 वर्ष या अधिक सजा वाले सभी अपराधों में घटनास्थल पर फॉरेंसिक टीम का निरीक्षण व वीडियोग्राफी अनिवार्य।',
        timelines: 'Forensic team visit at investigation commencement.',
      ),
      'BNSS_2023_187': (
        en: 'Allows 15 days police custody to be sought in parts during initial 40 days (60-day max detention) or 60 days (90-day max detention).',
        hi: '15 दिनों की पुलिस अभिरक्षा को प्रारंभिक 40 या 60 दिनों की अवधि में किश्तों में लिया जा सकता है।',
        timelines: '15 days PC within first 40/60 days; 60/90 days default bail.',
      ),
      'BNSS_2023_193': (
        en: 'Requires police to inform informant/victim of investigation progress within 90 days (including electronically) and complete rape/POCSO probes in 2 months.',
        hi: '90 दिनों में पीड़ित/सूचनाकर्ता को जांच प्रगति की सूचना (इलेक्ट्रॉनिक माध्यम सहित) तथा बलात्कार/POCSO जांच 2 माह में पूर्ण।',
        timelines: 'Victim progress update: 90 days; Rape/POCSO probe: 2 months.',
      ),
      'BNSS_2023_258': (
        en: 'Requires Sessions Judge to deliver judgment within 30 days of completing arguments, extendable up to 45 days for recorded reasons.',
        hi: 'सत्र न्यायाधीश को बहस पूर्ण होने के 30 दिनों के भीतर निर्णय देना होगा (लिखित कारणों से 45 दिन तक विस्तार)।',
        timelines: 'Judgment: 30 days (max 45 days).',
      ),
      'BNSS_2023_530': (
        en: 'Authorizes all trials, inquiries, and proceedings under BNSS to be held in electronic mode.',
        hi: 'BNSS के तहत सभी विचारण, जांच और कार्यवाहियों को इलेक्ट्रॉनिक माध्यम से संचालित करने की अनुमति।',
        timelines: 'Applicable throughout inquiry and trial.',
      ),
      'BNSS_2023_531': (
        en: 'Repeals CrPC 1973 while saving pending appeals, applications, trials, inquiries, and investigations instituted before 01/07/2024.',
        hi: 'CrPC 1973 को निरस्त करता है, किंतु 01/07/2024 से पूर्व संस्थित लंबित जांच, विचारण व अपीलों को सुरक्षित रखता है।',
        timelines: 'Savings effective 01/07/2024.',
      ),
    };

    for (final c in correspondences) {
      final srcId = c['source_section_id'] as String?;
      final tgtId = c['target_section_id'] as String?;
      final src = srcId != null ? secById[srcId] : null;
      final tgt = tgtId != null ? secById[tgtId] : null;
      final mType = c['mapping_type'] as String;
      final hasChange = c['has_change'] == true;

      final bnssNum = tgt?['section_number'] ?? '—';
      final crpcNum = src?['section_number'] ?? '—';
      final bnssTitleEn = tgt?['section_title_en'] ?? '';
      final crpcTitleEn = src?['section_title_en'] ?? '';
      final bnssTitleHi = (tgt?['section_title_hi'] as String?) ?? bnssTitleEn;
      final crpcTitleHi = (src?['section_title_hi'] as String?) ?? crpcTitleEn;

      final hiHighlight = tgtId != null ? keyHighlights[tgtId] : null;
      final explEn = hiHighlight != null
          ? hiHighlight.en
          : (mType == 'new_provision'
              ? 'New procedural provision introduced in BNSS s. $bnssNum ($bnssTitleEn).'
              : mType == 'repealed_or_omitted'
                  ? 'CrPC s. $crpcNum ($crpcTitleEn) omitted in BNSS 2023.'
                  : 'BNSS s. $bnssNum corresponds to CrPC s. $crpcNum${hasChange ? " (with procedural modifications)" : ""}.');
      final explHi = hiHighlight != null
          ? hiHighlight.hi
          : (mType == 'new_provision'
              ? 'BNSS धारा $bnssNum ($bnssTitleHi) में नया प्रक्रियात्मक प्रावधान।'
              : mType == 'repealed_or_omitted'
                  ? 'CrPC धारा $crpcNum ($crpcTitleHi) को BNSS 2023 में लोप किया गया है।'
                  : 'BNSS धारा $bnssNum का मिलान CrPC धारा $crpcNum से है${hasChange ? " (प्रक्रियात्मक संशोधनों सहित)" : ""}।');

      corrStmt.execute([
        c['id'],
        srcId,
        tgtId,
        'CRPC_1973',
        'BNSS_2023',
        mType,
        explEn,
        explHi,
        'NCRB Sankalan SectionTableBNSS.html',
        'SRC_NCRB_SANKALAN_BNSS',
        'needs_review',
        'source_table_only',
        'extracted_official_ncrb_html',
        'pending_clause_review',
        'verified_procedural_table',
        'pending_clause_check',
        hasChange ? 'verified_official_with_changes' : 'verified_official_exact',
        'Requires independent legal verification; pre-01/07/2024 cases remain governed by CrPC 1973 under BNSS s. 531.',
        'pending_human_review',
        '2026-12-18',
      ]);

      final prevSumEn = src != null ? 'CrPC Section $crpcNum: $crpcTitleEn' : 'No direct equivalent in CrPC 1973.';
      final prevSumHi = src != null ? 'CrPC धारा $crpcNum: $crpcTitleHi' : 'CrPC 1973 में कोई सीधा समकक्ष नहीं।';
      final newSumEn = tgt != null ? 'BNSS Section $bnssNum: $bnssTitleEn' : 'Omitted / no direct equivalent in BNSS 2023.';
      final newSumHi = tgt != null ? 'BNSS धारा $bnssNum: $bnssTitleHi' : 'BNSS 2023 में लोप / कोई सीधा समकक्ष नहीं।';

      cmpStmt.execute([
        'cmp_pc_${c['id']}',
        c['id'],
        prevSumEn,
        prevSumHi,
        newSumEn,
        newSumHi,
        explEn,
        hiHighlight != null ? 'Procedural timeline: ${hiHighlight.timelines}' : 'Refer to statutory text for exact procedural timelines and electronic compliance requirements.',
        'Pre-01/07/2024 pending trials, appeals, and investigations continue under CrPC 1973 (BNSS s. 531).',
        'Mapping classification: $mType per NCRB Sankalan CrPC-BNSS Table.',
        'partial',
        'needs_review',
        'SRC_NCRB_SANKALAN_BNSS',
        '2026-12-18',
      ]);
    }
    corrStmt.close();
    cmpStmt.close();

    // 4. Insert 17 Criminal Procedure Situations
    final catStmt = db.prepare('''
      INSERT INTO incident_categories (
        id, slug, title_en, title_hi, plain_description_en, plain_description_hi,
        key_elements_to_review_en, key_elements_to_review_hi, important_cautions_en, important_cautions_hi,
        display_order, verification_status, last_verified_at, law_domain
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ''');
    final refStmt = db.prepare('''
      INSERT INTO incident_section_references (
        id, incident_id, section_id, relevance_note_en, relevance_note_hi, is_primary, display_order
      ) VALUES (?, ?, ?, ?, ?, ?, ?)
    ''');

    int sitRefCount = 0;
    for (final cat in (sitData['categories'] as List).cast<Map<String, dynamic>>()) {
      catStmt.execute([
        cat['id'],
        cat['slug'],
        cat['title_en'],
        cat['title_hi'],
        cat['plain_description_en'],
        cat['plain_description_hi'],
        cat['key_elements_to_review_en'],
        cat['key_elements_to_review_hi'],
        cat['important_cautions_en'],
        cat['important_cautions_hi'],
        cat['display_order'],
        'needs_review',
        '2026-12-18',
        'procedure',
      ]);

      final refs = (cat['refs'] as List).cast<String>();
      for (var i = 0; i < refs.length; i++) {
        final secId = refs[i];
        if (!secById.containsKey(secId)) continue;
        final isBnss = secId.startsWith('BNSS_');
        refStmt.execute([
          'ref_${cat['id']}_$secId',
          cat['id'],
          secId,
          isBnss ? 'Primary BNSS 2023 procedural provision' : 'Corresponding historical CrPC 1973 provision',
          isBnss ? 'BNSS 2023 का प्रमुख प्रक्रियात्मक प्रावधान' : 'पूर्ववर्ती CrPC 1973 का समकक्ष प्रावधान',
          isBnss ? 1 : 0,
          i + 1,
        ]);
        sitRefCount++;
      }
    }
    catStmt.close();
    refStmt.close();

    // 5. Rebuild FTS5 index to include all newly inserted CrPC & BNSS records
    db.execute("INSERT INTO legal_sections_fts(legal_sections_fts) VALUES('rebuild');");
    db.execute("INSERT OR REPLACE INTO dataset_meta (meta_key, meta_value) VALUES ('dataset_version', '2026.12.18-phaseC-crpc-bnss-staging');");
    db.execute("INSERT OR REPLACE INTO dataset_meta (meta_key, meta_value) VALUES ('last_verified_at', '2026-12-18');");

    db.execute('COMMIT;');

    final integrity = db.select('PRAGMA integrity_check;').first.values.first;
    final fkViolations = db.select('PRAGMA foreign_key_check;');
    db.execute("INSERT INTO legal_sections_fts(legal_sections_fts) VALUES('integrity-check');");

    final afterSections = db.select('SELECT COUNT(*) FROM legal_sections;').first.values.first as int;
    final afterCorr = db.select('SELECT COUNT(*) FROM section_correspondences;').first.values.first as int;
    final afterCmp = db.select('SELECT COUNT(*) FROM legal_comparisons;').first.values.first as int;
    final afterSit = db.select('SELECT COUNT(*) FROM incident_categories;').first.values.first as int;
    final ftsBail = db.select("SELECT COUNT(*) FROM legal_sections_fts WHERE legal_sections_fts MATCH 'bail';").first.values.first;
    final ftsJamanat = db.select("SELECT COUNT(*) FROM legal_sections_fts WHERE legal_sections_fts MATCH 'जमानत';").first.values.first;

    db.execute('ANALYZE;');
    db.execute('VACUUM;');

    final bytes = await outDbFile.readAsBytes();
    final sha = sha256.convert(bytes).toString().toUpperCase();

    stdout.writeln('=== PHASE C DATABASE BUILD & VALIDATION ===');
    stdout.writeln('Before: sections=$beforeSections, corr=$beforeCorr, cmp=$beforeCmp, situations=$beforeSit');
    stdout.writeln('After:  sections=$afterSections, corr=$afterCorr, cmp=$afterCmp, situations=$afterSit (proc_refs=$sitRefCount)');
    stdout.writeln('Phase C Hindi coverage: accepted=$hiAccepted, unavailable=$hiUnavailable');
    stdout.writeln('DB size: ${bytes.length} bytes | SHA-256: $sha');
    stdout.writeln('PRAGMA integrity_check: $integrity | FK violations: ${fkViolations.length} | FTS5("bail")=$ftsBail | FTS5("जमानत")=$ftsJamanat');
  } finally {
    db.close();
  }
}

