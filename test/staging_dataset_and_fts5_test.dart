import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  final dbFactory = databaseFactoryFfi;
  late Database db;

  setUpAll(() async {
    final dbPath = '${Directory.current.path}/tools/legal_pipeline/staging/chittortech_legal_full_staging.db';
    expect(File(dbPath).existsSync(), isTrue, reason: 'Staging DB must exist at $dbPath');
    db = await dbFactory.openDatabase(dbPath, options: OpenDatabaseOptions(readOnly: true));
  });

  tearDownAll(() async {
    await db.close();
  });

  test('PRAGMA integrity_check and foreign_key_check pass on staging DB', () async {
    final integrity = await db.rawQuery('PRAGMA integrity_check;');
    expect(integrity.first.values.first, 'ok');
    final fk = await db.rawQuery('PRAGMA foreign_key_check;');
    expect(fk, isEmpty);
  });

  test('Staging DB contains expected IPC, BNS, and subsection counts', () async {
    final total = sqfliteFirstIntValue(await db.rawQuery('SELECT COUNT(*) FROM legal_sections;'));
    final bnsCount = sqfliteFirstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM legal_sections WHERE act_code = 'BNS_2023';"),
    );
    final ipcCount = sqfliteFirstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM legal_sections WHERE act_code = 'IPC_1860';"),
    );
    final subCount = sqfliteFirstIntValue(await db.rawQuery('SELECT COUNT(*) FROM legal_subsections;'));
    final corrCount = sqfliteFirstIntValue(await db.rawQuery('SELECT COUNT(*) FROM section_correspondences;'));

    expect(total, 942);
    expect(bnsCount, 368); // 358 numbered BNS sections + 10 BNS subsection compat entries
    expect(ipcCount, 574);
    expect(subCount, 276);
    expect(corrCount, 921);
  });

  test('All 18 preliminary IDs and BNS 351(3) are preserved', () async {
    const requiredIds = [
      'IPC_1860_34',
      'IPC_1860_302',
      'IPC_1860_323',
      'IPC_1860_379',
      'IPC_1860_420',
      'IPC_1860_426',
      'IPC_1860_447',
      'IPC_1860_506',
      'BNS_2023_3_5',
      'BNS_2023_103_1',
      'BNS_2023_103_2',
      'BNS_2023_115_2',
      'BNS_2023_303_2',
      'BNS_2023_304',
      'BNS_2023_318_4',
      'BNS_2023_324_2',
      'BNS_2023_329_3',
      'BNS_2023_351_2',
      'BNS_2023_351_3',
    ];
    for (final id in requiredIds) {
      final rows = await db.query('legal_sections', columns: ['id'], where: 'id = ?', whereArgs: [id]);
      expect(rows, isNotEmpty, reason: 'Missing preserved section ID: $id');
    }
  });

  test('CORR-02: IPC 506 maps to both BNS 351(2) and BNS 351(3)', () async {
    final rows = await db.query(
      'section_correspondences',
      columns: ['target_section_id', 'mapping_type'],
      where: 'source_section_id = ?',
      whereArgs: ['IPC_1860_506'],
    );
    final targets = rows.map((r) => r['target_section_id'] as String).toSet();
    expect(targets, containsAll(['BNS_2023_351_2', 'BNS_2023_351_3']));
  });

  test('Exact section lookup and FTS5 keyword search work', () async {
    final ipc302 = await db.query(
      'legal_sections',
      where: 'act_code = ? AND section_number = ?',
      whereArgs: ['IPC_1860', '302'],
    );
    expect(ipc302, hasLength(1));
    expect((ipc302.first['legal_text_en'] as String).toLowerCase(), contains('whoever commits murder'));

    final ipc506 = await db.query(
      'legal_sections',
      where: 'act_code = ? AND section_number = ?',
      whereArgs: ['IPC_1860', '506'],
    );
    expect(ipc506, hasLength(1));
    expect((ipc506.first['legal_text_en'] as String).toLowerCase(), contains('criminal intimidation'));

    final bns103 = await db.query(
      'legal_sections',
      where: 'act_code = ? AND section_number = ?',
      whereArgs: ['BNS_2023', '103'],
    );
    expect(bns103, hasLength(1));
    expect((bns103.first['legal_text_en'] as String).toLowerCase(), contains('murder'));

    final ftsMurder = await db.rawQuery(
      "SELECT s.id FROM legal_sections_fts f JOIN legal_sections s ON s.rowid = f.rowid WHERE legal_sections_fts MATCH 'murder';",
    );
    expect(ftsMurder.length, greaterThanOrEqualTo(10));

    final ftsIntimidation = await db.rawQuery(
      "SELECT s.id FROM legal_sections_fts f JOIN legal_sections s ON s.rowid = f.rowid WHERE legal_sections_fts MATCH 'intimidation';",
    );
    expect(ftsIntimidation, isNotEmpty);
  });

  test('No record is falsely marked verified while source is unavailable', () async {
    final badVerified = await db.rawQuery(
      "SELECT id FROM legal_sections WHERE verification_status = 'verified' AND (english_verification_status = 'source_unavailable' OR hindi_verification_status = 'source_unavailable');",
    );
    expect(badVerified, isEmpty);
  });

  test('No malformed Unicode replacement chars or duplicate section keys', () async {
    final malformed = await db.rawQuery(
      "SELECT id FROM legal_sections WHERE legal_text_en LIKE '%\uFFFD%';",
    );
    expect(malformed, isEmpty);

    final dups = await db.rawQuery(
      'SELECT act_code, section_number, COUNT(*) AS c FROM legal_sections GROUP BY act_code, section_number HAVING c > 1;',
    );
    expect(dups, isEmpty);
  });

  test('Phase 4: 5 repealed IPC sections (161-165) and 20 unresolved IPC provisions have accurate metadata', () async {
    for (final num in ['161', '162', '163', '164', '165']) {
      final rows = await db.query(
        'legal_sections',
        where: 'act_code = ? AND section_number = ?',
        whereArgs: ['IPC_1860', num],
      );
      expect(rows, hasLength(1));
      expect(rows.first['repeal_status'], 'repealed');
      expect((rows.first['amendment_act'] as String), contains('1988'));
    }

    const unresolved20 = [
      '29A', '153AA', '153B', '166A', '166B', '174A', '195A', '228A', '229A',
      '326A', '326B', '354A', '354B', '354C', '354D', '366B', '370A', '376AB', '376DA', '376E',
    ];
    for (final num in unresolved20) {
      final rows = await db.query(
        'legal_sections',
        where: 'act_code = ? AND section_number = ?',
        whereArgs: ['IPC_1860', num],
      );
      expect(rows, hasLength(1), reason: 'Missing IPC $num');
      expect(rows.first['english_verification_status'], 'source_unavailable');
      expect(rows.first['amendment_act'], isNotNull);
      expect(rows.first['gap_classification'], isNotNull);
    }

    final clauseReviewed = sqfliteFirstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM section_correspondences WHERE clause_comparison_status = 'clause_reviewed_awaiting_human_signoff';"),
    );
    expect(clauseReviewed, greaterThanOrEqualTo(6));

    final humanApproved = sqfliteFirstIntValue(
      await db.rawQuery("SELECT COUNT(*) FROM section_correspondences WHERE human_approval_status = 'human_approved';"),
    );
    expect(humanApproved, 0);

    final bns106 = await db.query('legal_sections', where: 'id = ?', whereArgs: ['BNS_2023_106']);
    expect((bns106.first['verification_notes'] as String), contains('106'));
    expect((bns106.first['verification_notes'] as String), contains('S.O. 850(E)'));

    final amdCount = sqfliteFirstIntValue(await db.rawQuery('SELECT COUNT(*) FROM amendment_history;'));
    expect(amdCount, 9);
  });

  test('Phase 4: FTS5 queries work across required legal topics', () async {
    for (final term in [
      'murder',
      'cheating',
      'stalking',
      'trafficking',
      'acid',
      '"criminal intimidation"',
      '"sexual harassment"',
      '"criminal trespass"',
      '"electronic record"',
    ]) {
      final rows = await db.rawQuery(
        'SELECT s.id FROM legal_sections_fts f JOIN legal_sections s ON s.rowid = f.rowid WHERE legal_sections_fts MATCH ?;',
        [term],
      );
      expect(rows, isNotEmpty, reason: 'Expected FTS5 results for $term');
    }
  });
}

int? sqfliteFirstIntValue(List<Map<String, Object?>> list) {
  if (list.isEmpty || list.first.isEmpty) return null;
  final v = list.first.values.first;
  if (v is int) return v;
  if (v is num) return v.toInt();
  return null;
}
