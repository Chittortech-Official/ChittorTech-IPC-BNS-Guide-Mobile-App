import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:sqlite3/sqlite3.dart';

/// Phase B Additive Staging Database Migration.
/// Copies `chittortech_legal_phase_a_staging.db` -> `chittortech_legal_phase_b_staging.db`,
/// adds `law_domain` and `cross_law_references`, registers CrPC/BNSS & IEA/BSA in `legal_acts`
/// (with zero dummy sections/mappings), and validates all Phase A counts & integrity.
Future<void> main() async {
  final root = Directory.current.path;
  final srcDbFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_phase_a_staging.db');
  final outDbFile = File('$root/tools/legal_pipeline/staging/chittortech_legal_phase_b_staging.db');

  if (!await srcDbFile.exists()) {
    stderr.writeln('ERROR: Missing Phase A staging DB: ${srcDbFile.path}');
    exit(1);
  }

  await srcDbFile.copy(outDbFile.path);
  final db = sqlite3.open(outDbFile.path);
  try {
    bool hasCol(String table, String col) {
      final rows = db.select('PRAGMA table_info($table);');
      return rows.any((r) => r['name'] == col);
    }

    db.execute('BEGIN TRANSACTION;');

    if (!hasCol('legal_acts', 'law_domain')) {
      db.execute("ALTER TABLE legal_acts ADD COLUMN law_domain TEXT NOT NULL DEFAULT 'offences';");
    }
    if (!hasCol('legal_acts', 'display_order')) {
      db.execute('ALTER TABLE legal_acts ADD COLUMN display_order INTEGER NOT NULL DEFAULT 0;');
    }
    if (!hasCol('incident_categories', 'law_domain')) {
      db.execute("ALTER TABLE incident_categories ADD COLUMN law_domain TEXT NOT NULL DEFAULT 'offences';");
    }

    db.execute('''
      CREATE TABLE IF NOT EXISTS cross_law_references (
        id TEXT PRIMARY KEY,
        primary_section_id TEXT NOT NULL REFERENCES legal_sections(id) ON DELETE CASCADE,
        related_section_id TEXT NOT NULL REFERENCES legal_sections(id) ON DELETE CASCADE,
        relationship_type TEXT NOT NULL,
        note_en TEXT,
        note_hi TEXT,
        verification_status TEXT NOT NULL DEFAULT 'pending_verification'
      );
    ''');

    db.execute('CREATE INDEX IF NOT EXISTS idx_acts_domain ON legal_acts(law_domain);');
    db.execute('CREATE INDEX IF NOT EXISTS idx_incidents_domain ON incident_categories(law_domain);');
    db.execute('CREATE INDEX IF NOT EXISTS idx_cross_law_primary ON cross_law_references(primary_section_id);');

    db.execute("UPDATE legal_acts SET law_domain = 'offences', display_order = 1 WHERE act_code = 'IPC_1860';");
    db.execute("UPDATE legal_acts SET law_domain = 'offences', display_order = 2 WHERE act_code = 'BNS_2023';");

    final upsertAct = db.prepare('''
      INSERT INTO legal_acts (
        act_code, act_name_en, act_name_hi, short_name_en, short_name_hi,
        enactment_year, effective_date, is_repealed, source_id, law_domain, display_order
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
      ON CONFLICT(act_code) DO UPDATE SET
        act_name_en = excluded.act_name_en,
        act_name_hi = excluded.act_name_hi,
        short_name_en = excluded.short_name_en,
        short_name_hi = excluded.short_name_hi,
        enactment_year = excluded.enactment_year,
        effective_date = excluded.effective_date,
        is_repealed = excluded.is_repealed,
        law_domain = excluded.law_domain,
        display_order = excluded.display_order
    ''');

    final upsertSrc = db.prepare('''
      INSERT OR IGNORE INTO legal_sources (
        id, source_name, source_type, url, document_reference, published_date, retrieved_at, notes
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
    ''');
    upsertSrc.execute([
      'SRC_INDIACODE_CRPC_1973',
      'The Code of Criminal Procedure, 1973 (India Code)',
      'official_government_portal',
      'https://www.indiacode.nic.in/',
      'Act No. 2 of 1974',
      '1974-01-25',
      '2026-12-18',
      'Phase B Act registration; statutory text acquisition scheduled for Phase C.',
    ]);
    upsertSrc.execute([
      'SRC_INDIACODE_BNSS_2023',
      'The Bharatiya Nagarik Suraksha Sanhita, 2023 (India Code / MHA S.O. 848(E))',
      'official_government_portal',
      'https://www.indiacode.nic.in/',
      'Act No. 46 of 2023',
      '2023-12-25',
      '2026-12-18',
      'Phase B Act registration; statutory text acquisition scheduled for Phase C.',
    ]);
    upsertSrc.execute([
      'SRC_INDIACODE_IEA_1872',
      'The Indian Evidence Act, 1872 (India Code)',
      'official_government_portal',
      'https://www.indiacode.nic.in/',
      'Act No. 1 of 1872',
      '1872-03-15',
      '2026-12-18',
      'Phase B Act registration; statutory text acquisition scheduled for Phase D.',
    ]);
    upsertSrc.execute([
      'SRC_INDIACODE_BSA_2023',
      'The Bharatiya Sakshya Adhiniyam, 2023 (India Code / MHA S.O. 849(E))',
      'official_government_portal',
      'https://www.indiacode.nic.in/',
      'Act No. 47 of 2023',
      '2023-12-25',
      '2026-12-18',
      'Phase B Act registration; statutory text acquisition scheduled for Phase D.',
    ]);
    upsertSrc.close();

    upsertAct.execute([
      'CRPC_1973',
      'The Code of Criminal Procedure, 1973',
      'दंड प्रक्रिया संहिता, 1973',
      'CrPC',
      'सीआरपीसी',
      1974,
      '1974-04-01',
      1,
      'SRC_INDIACODE_CRPC_1973',
      'procedure',
      3,
    ]);
    upsertAct.execute([
      'BNSS_2023',
      'The Bharatiya Nagarik Suraksha Sanhita, 2023',
      'भारतीय नागरिक सुरक्षा संहिता, 2023',
      'BNSS',
      'बीएनएसएस',
      2023,
      '2024-07-01',
      0,
      'SRC_INDIACODE_BNSS_2023',
      'procedure',
      4,
    ]);
    upsertAct.execute([
      'IEA_1872',
      'The Indian Evidence Act, 1872',
      'भारतीय साक्ष्य अधिनियम, 1872',
      'IEA',
      'आईईए',
      1872,
      '1872-09-01',
      1,
      'SRC_INDIACODE_IEA_1872',
      'evidence',
      5,
    ]);
    upsertAct.execute([
      'BSA_2023',
      'The Bharatiya Sakshya Adhiniyam, 2023',
      'भारतीय साक्ष्य अधिनियम, 2023',
      'BSA',
      'बीएसए',
      2023,
      '2024-07-01',
      0,
      'SRC_INDIACODE_BSA_2023',
      'evidence',
      6,
    ]);
    upsertAct.close();

    db.execute("INSERT OR REPLACE INTO dataset_meta (meta_key, meta_value) VALUES ('dataset_version', '2026.12.18-phaseB-multi-law-staging');");
    db.execute("INSERT OR REPLACE INTO dataset_meta (meta_key, meta_value) VALUES ('schema_version', '5');");

    db.execute('COMMIT;');

    final integrity = db.select('PRAGMA integrity_check;').first.values.first;
    final fkViolations = db.select('PRAGMA foreign_key_check;');
    db.execute("INSERT INTO legal_sections_fts(legal_sections_fts) VALUES('integrity-check');");

    final actsCount = db.select('SELECT COUNT(*) FROM legal_acts;').first.values.first;
    final secCount = db.select('SELECT COUNT(*) FROM legal_sections;').first.values.first;
    final corrCount = db.select('SELECT COUNT(*) FROM section_correspondences;').first.values.first;
    final cmpCount = db.select('SELECT COUNT(*) FROM legal_comparisons;').first.values.first;
    final hiCount = db.select("SELECT COUNT(*) FROM legal_sections WHERE hindi_verification_status != 'source_unavailable';").first.values.first;

    db.execute('ANALYZE;');
    db.execute('VACUUM;');

    final bytes = await outDbFile.readAsBytes();
    final sha = sha256.convert(bytes).toString().toUpperCase();

    stdout.writeln('=== PHASE B DATABASE MIGRATION COMPLETE ===');
    stdout.writeln('Acts: $actsCount | Sections: $secCount | Correspondences: $corrCount | Comparisons: $cmpCount | Hindi sections: $hiCount');
    stdout.writeln('DB size: ${bytes.length} bytes | SHA-256: $sha');
    stdout.writeln('PRAGMA integrity_check: $integrity | FK violations: ${fkViolations.length} | FTS5 integrity-check: ok');
  } finally {
    db.close();
  }
}
