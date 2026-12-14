import 'package:sqflite/sqflite.dart';
import '../../core/utils/search_query_parser.dart';
import '../local/database_helper.dart';
import '../models/legal_section.dart';
import '../models/section_correspondence.dart';

class DatasetInfo {
  const DatasetInfo({
    required this.version,
    required this.lastVerifiedAt,
    required this.totalSections,
    required this.verifiedSections,
  });

  final String version;
  final String lastVerifiedAt;
  final int totalSections;
  final int verifiedSections;
}

/// Pairs a [LegalSection] with its mapped IPC/BNS correspondences for inline display.
class SectionWithMappings {
  const SectionWithMappings({
    required this.section,
    required this.correspondences,
  });

  final LegalSection section;
  final List<SectionCorrespondence> correspondences;

  SectionCorrespondence? get primaryCorrespondence =>
      correspondences.isNotEmpty ? correspondences.first : null;
}

class LegalRepository {
  LegalRepository({Database? legalDb}) : _overrideDb = legalDb;

  final Database? _overrideDb;

  Database get _db => _overrideDb ?? DatabaseHelper.instance.legalDb;

  Future<List<LegalSection>> searchSections(
    String rawQuery, {
    String? actFilter,
    int limit = 30,
  }) async {
    final parsed = SearchQueryParser.parse(rawQuery);
    final effectiveAct = actFilter ?? parsed.actFilter;

    if (rawQuery.trim().isEmpty) {
      final rows = await _db.query(
        'legal_sections',
        where: effectiveAct != null ? 'act_code = ?' : null,
        whereArgs: effectiveAct != null ? [effectiveAct] : null,
        orderBy: 'act_code ASC, section_sort_key ASC',
        limit: limit,
      );
      return rows.map(LegalSection.fromMap).toList();
    }

    final whereClauses = <String>[];
    final args = <Object?>[];

    if (effectiveAct != null) {
      whereClauses.add('act_code = ?');
      args.add(effectiveAct);
    }

    if (parsed.hasSectionNumber) {
      whereClauses.add('(section_number = ? OR section_number LIKE ?)');
      args.add(parsed.sectionNumber);
      args.add('${parsed.sectionNumber}%');
    }

    if (parsed.keywords.isNotEmpty) {
      final like = '%${parsed.keywords}%';
      whereClauses.add(
        '(section_title_en LIKE ? OR section_title_hi LIKE ? OR '
        'keywords_en LIKE ? OR keywords_hi LIKE ? OR '
        'short_explanation_en LIKE ?)',
      );
      args.addAll([like, like, like, like, like]);
    }

    final whereSql = whereClauses.isEmpty ? null : whereClauses.join(' AND ');
    final rows = await _db.query(
      'legal_sections',
      where: whereSql,
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'section_sort_key ASC',
      limit: limit,
    );

    return rows.map(LegalSection.fromMap).toList();
  }

  /// Searches sections and attaches their correspondences in a batch query
  /// so UI cards can display "IPC 302 -> BNS 103(1)" inline without extra taps.
  Future<List<SectionWithMappings>> searchSectionsWithMappings(
    String rawQuery, {
    String? actFilter,
    int limit = 30,
  }) async {
    final sections = await searchSections(rawQuery, actFilter: actFilter, limit: limit);
    if (sections.isEmpty) return [];

    final ids = sections.map((s) => s.id).toList();
    final placeholders = List.filled(ids.length, '?').join(',');
    final corrRows = await _db.query(
      'section_correspondences',
      where: 'source_section_id IN ($placeholders) OR target_section_id IN ($placeholders)',
      whereArgs: [...ids, ...ids],
    );

    final neededSectionIds = <String>{};
    for (final r in corrRows) {
      final sId = r['source_section_id'] as String?;
      final tId = r['target_section_id'] as String?;
      if (sId != null) neededSectionIds.add(sId);
      if (tId != null) neededSectionIds.add(tId);
    }

    final sectionById = <String, LegalSection>{for (final s in sections) s.id: s};
    final missingIds = neededSectionIds.where((id) => !sectionById.containsKey(id)).toList();
    if (missingIds.isNotEmpty) {
      final fetched = await getSectionsByIds(missingIds);
      for (final s in fetched) {
        sectionById[s.id] = s;
      }
    }

    final corrsBySection = <String, List<SectionCorrespondence>>{};
    for (final row in corrRows) {
      final srcId = row['source_section_id'] as String?;
      final tgtId = row['target_section_id'] as String?;
      final corr = SectionCorrespondence.fromMap(
        row,
        sourceSection: srcId != null ? sectionById[srcId] : null,
        targetSection: tgtId != null ? sectionById[tgtId] : null,
      );
      if (srcId != null) {
        corrsBySection.putIfAbsent(srcId, () => []).add(corr);
      }
      if (tgtId != null && tgtId != srcId) {
        corrsBySection.putIfAbsent(tgtId, () => []).add(corr);
      }
    }

    return sections
        .map((s) => SectionWithMappings(
              section: s,
              correspondences: corrsBySection[s.id] ?? const [],
            ))
        .toList();
  }

  Future<LegalSection?> getSectionById(String id) async {
    final rows = await _db.query(
      'legal_sections',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return LegalSection.fromMap(rows.first);
  }

  Future<List<LegalSection>> getSectionsByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final placeholders = List.filled(ids.length, '?').join(',');
    final rows = await _db.query(
      'legal_sections',
      where: 'id IN ($placeholders)',
      whereArgs: ids,
    );
    final byId = {for (final r in rows) r['id'] as String: LegalSection.fromMap(r)};
    return [for (final id in ids) if (byId.containsKey(id)) byId[id]!];
  }

  Future<SectionCorrespondence?> getCorrespondenceById(String correspondenceId) async {
    final rows = await _db.query(
      'section_correspondences',
      where: 'id = ?',
      whereArgs: [correspondenceId],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return _hydrateCorrespondence(rows.first);
  }

  /// Returns all correspondences paired with comparison records for Notable Changes.
  Future<List<SectionCorrespondence>> getAllCorrespondencesWithComparisons() async {
    final rows = await _db.query('section_correspondences');
    final results = <SectionCorrespondence>[];
    for (final row in rows) {
      results.add(await _hydrateCorrespondence(row));
    }
    return results;
  }

  Future<List<SectionCorrespondence>> getCorrespondencesForSection(String sectionId) async {
    final rows = await _db.query(
      'section_correspondences',
      where: 'source_section_id = ? OR target_section_id = ?',
      whereArgs: [sectionId, sectionId],
    );

    final results = <SectionCorrespondence>[];
    for (final row in rows) {
      results.add(await _hydrateCorrespondence(row));
    }
    return results;
  }

  Future<SectionCorrespondence> _hydrateCorrespondence(Map<String, Object?> row) async {
    final srcId = row['source_section_id'] as String?;
    final tgtId = row['target_section_id'] as String?;
    final corrId = row['id'] as String;

    final srcSec = srcId != null ? await getSectionById(srcId) : null;
    final tgtSec = tgtId != null ? await getSectionById(tgtId) : null;

    final compRows = await _db.query(
      'legal_comparisons',
      where: 'correspondence_id = ?',
      whereArgs: [corrId],
      limit: 1,
    );
    final comp = compRows.isNotEmpty ? LegalComparison.fromMap(compRows.first) : null;

    return SectionCorrespondence.fromMap(
      row,
      sourceSection: srcSec,
      targetSection: tgtSec,
      comparison: comp,
    );
  }

  Future<DatasetInfo> getDatasetInfo() async {
    final metaRows = await _db.query('dataset_metadata');
    final meta = {for (final r in metaRows) r['key'] as String: r['value'] as String};

    final totalRes = await _db.rawQuery('SELECT COUNT(*) as cnt FROM legal_sections');
    final verifiedRes = await _db.rawQuery(
      "SELECT COUNT(*) as cnt FROM legal_sections WHERE verification_status = 'verified'",
    );

    return DatasetInfo(
      version: meta['dataset_version'] ?? '2026.12.1',
      lastVerifiedAt: meta['last_verified_at'] ?? 'Pending full verification',
      totalSections: (totalRes.first['cnt'] as int?) ?? 0,
      verifiedSections: (verifiedRes.first['cnt'] as int?) ?? 0,
    );
  }
}
