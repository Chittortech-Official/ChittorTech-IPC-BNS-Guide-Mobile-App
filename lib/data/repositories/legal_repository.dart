import 'package:sqflite/sqflite.dart';
import '../../core/constants/legal_domain.dart';
import '../../core/utils/search_query_parser.dart';
import '../local/database_helper.dart';
import '../models/legal_section.dart';
import '../models/section_correspondence.dart';

class ChapterSummary {
  const ChapterSummary({
    required this.chapterNumber,
    required this.chapterTitleEn,
  });

  final String chapterNumber;
  final String chapterTitleEn;
}

class SearchPageResult {
  const SearchPageResult({
    required this.items,
    required this.totalCount,
    required this.hasMore,
  });

  final List<SectionWithMappings> items;
  final int totalCount;
  final bool hasMore;
}

class DatasetInfo {
  const DatasetInfo({
    required this.version,
    required this.lastVerifiedAt,
    required this.totalSections,
    required this.verifiedSections,
    this.ipcCount = 0,
    this.bnsCount = 0,
    this.bnsNumberedCount = 0,
    this.bnsCompatCount = 0,
    this.correspondencesCount = 0,
    this.subsectionsCount = 0,
    this.repealedCount = 0,
    this.unresolvedIpcCount = 0,
  });

  final String version;
  final String lastVerifiedAt;
  final int totalSections;
  final int verifiedSections;
  final int ipcCount;
  final int bnsCount;
  final int bnsNumberedCount;
  final int bnsCompatCount;
  final int correspondencesCount;
  final int subsectionsCount;
  final int repealedCount;
  final int unresolvedIpcCount;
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

  Future<List<ChapterSummary>> getChaptersForAct(String actCode) async {
    try {
      final rows = await _db.rawQuery(
        'SELECT chapter_number, MIN(chapter_title_en) AS chapter_title_en '
        'FROM legal_sections '
        'WHERE act_code = ? AND chapter_number IS NOT NULL AND chapter_number != "" '
        'GROUP BY chapter_number '
        'ORDER BY MIN(section_sort_key) ASC',
        [actCode],
      );
      return rows
          .map((r) => ChapterSummary(
                chapterNumber: r['chapter_number'] as String,
                chapterTitleEn: (r['chapter_title_en'] as String?) ?? 'Chapter ${r['chapter_number']}',
              ))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<SearchPageResult> searchSectionsWithMappingsPaged(
    String rawQuery, {
    String? actFilter,
    String? chapterNumber,
    int limit = 30,
    int offset = 0,
    bool excludeBnsCompatIds = true,
  }) async {
    final parsed = SearchQueryParser.parse(rawQuery);
    final effectiveAct = actFilter ?? parsed.actFilter;

    List<Map<String, Object?>> rows = [];
    int totalCount = 0;

    if (rawQuery.trim().isEmpty) {
      final whereParts = <String>[];
      final whereArgs = <Object?>[];
      if (effectiveAct != null) {
        whereParts.add('act_code = ?');
        whereArgs.add(effectiveAct);
      }
      if (chapterNumber != null) {
        whereParts.add('chapter_number = ?');
        whereArgs.add(chapterNumber);
      }
      if (excludeBnsCompatIds) {
        whereParts.add("NOT (act_code = 'BNS_2023' AND section_number LIKE '%(%')");
      }
      final whereSql = whereParts.isEmpty ? null : whereParts.join(' AND ');
      final cntRes = await _db.rawQuery(
        'SELECT COUNT(*) FROM legal_sections${whereSql != null ? ' WHERE $whereSql' : ''}',
        whereArgs,
      );
      totalCount = (cntRes.first.values.first as int?) ?? 0;
      rows = await _db.query(
        'legal_sections',
        where: whereSql,
        whereArgs: whereArgs.isEmpty ? null : whereArgs,
        orderBy: 'act_code ASC, section_sort_key ASC',
        limit: limit,
        offset: offset,
      );
    } else {
      bool usedFts = false;
      if (parsed.keywords.isNotEmpty && !parsed.hasSectionNumber) {
        try {
          final ftsToken = parsed.keywords
              .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), ' ')
              .trim()
              .split(RegExp(r'\s+'))
              .where((t) => t.isNotEmpty)
              .map((t) => '$t*')
              .join(' ');
          if (ftsToken.isNotEmpty) {
            final actClause = effectiveAct != null ? ' AND s.act_code = ?' : '';
            final chapClause = chapterNumber != null ? ' AND s.chapter_number = ?' : '';
            final compatClause = excludeBnsCompatIds
                ? " AND NOT (s.act_code = 'BNS_2023' AND s.section_number LIKE '%(%')"
                : '';
            final baseArgs = <Object?>[
              ftsToken,
              if (effectiveAct != null) effectiveAct,
              if (chapterNumber != null) chapterNumber,
            ];
            final cntRes = await _db.rawQuery(
              'SELECT COUNT(*) FROM legal_sections_fts f '
              'JOIN legal_sections s ON s.rowid = f.rowid '
              'WHERE legal_sections_fts MATCH ?$actClause$chapClause$compatClause',
              baseArgs,
            );
            totalCount = (cntRes.first.values.first as int?) ?? 0;
            if (totalCount > 0) {
              usedFts = true;
              rows = await _db.rawQuery(
                'SELECT s.* FROM legal_sections_fts f '
                'JOIN legal_sections s ON s.rowid = f.rowid '
                'WHERE legal_sections_fts MATCH ?$actClause$chapClause$compatClause '
                'ORDER BY rank LIMIT ? OFFSET ?',
                [...baseArgs, limit, offset],
              );
            }
          }
        } catch (_) {}
      }

      if (!usedFts) {
        final whereClauses = <String>[];
        final args = <Object?>[];
        if (effectiveAct != null) {
          whereClauses.add('act_code = ?');
          args.add(effectiveAct);
        }
        if (chapterNumber != null) {
          whereClauses.add('chapter_number = ?');
          args.add(chapterNumber);
        }
        if (excludeBnsCompatIds && !parsed.hasSectionNumber) {
          whereClauses.add("NOT (act_code = 'BNS_2023' AND section_number LIKE '%(%')");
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
            'short_explanation_en LIKE ? OR short_explanation_hi LIKE ? OR '
            'legal_text_en LIKE ? OR legal_text_hi LIKE ?)',
          );
          args.addAll([like, like, like, like, like, like, like, like]);
        }
        final whereSql = whereClauses.isEmpty ? null : whereClauses.join(' AND ');
        final cntRes = await _db.rawQuery(
          'SELECT COUNT(*) FROM legal_sections${whereSql != null ? ' WHERE $whereSql' : ''}',
          args,
        );
        totalCount = (cntRes.first.values.first as int?) ?? 0;
        rows = await _db.query(
          'legal_sections',
          where: whereSql,
          whereArgs: args.isEmpty ? null : args,
          orderBy: 'section_sort_key ASC',
          limit: limit,
          offset: offset,
        );
      }
    }

    final sections = rows.map(LegalSection.fromMap).toList();
    final items = await _attachMappingsBatch(sections);
    return SearchPageResult(
      items: items,
      totalCount: totalCount,
      hasMore: offset + items.length < totalCount,
    );
  }

  Future<List<SectionWithMappings>> _attachMappingsBatch(List<LegalSection> sections) async {
    if (sections.isEmpty) return const [];
    final ids = sections.map((s) => s.id).toList();
    final placeholders = List.filled(ids.length, '?').join(',');
    final corrRows = await _db.rawQuery(
      'SELECT * FROM section_correspondences '
      'WHERE source_section_id IN ($placeholders) OR target_section_id IN ($placeholders)',
      [...ids, ...ids],
    );

    final relatedIds = <String>{};
    for (final r in corrRows) {
      final sId = r['source_section_id'] as String?;
      final tId = r['target_section_id'] as String?;
      if (sId != null) relatedIds.add(sId);
      if (tId != null) relatedIds.add(tId);
    }
    final relatedSections = await getSectionsByIds(relatedIds.toList());
    final secMap = {
      for (final s in sections) s.id: s,
      for (final s in relatedSections) s.id: s,
    };

    final bySecId = <String, List<SectionCorrespondence>>{};
    for (final r in corrRows) {
      final sId = r['source_section_id'] as String?;
      final tId = r['target_section_id'] as String?;
      final corr = SectionCorrespondence.fromMap(
        r,
        sourceSection: sId != null ? secMap[sId] : null,
        targetSection: tId != null ? secMap[tId] : null,
      );
      if (sId != null) bySecId.putIfAbsent(sId, () => []).add(corr);
      if (tId != null && tId != sId) bySecId.putIfAbsent(tId, () => []).add(corr);
    }

    return sections
        .map((s) => SectionWithMappings(section: s, correspondences: bySecId[s.id] ?? const []))
        .toList();
  }

  Future<List<LegalSection>> searchSections(
    String rawQuery, {
    String? actFilter,
    int limit = 600,
    bool excludeBnsCompatIds = true,
  }) async {
    final parsed = SearchQueryParser.parse(rawQuery);
    final effectiveAct = actFilter ?? parsed.actFilter;

    if (rawQuery.trim().isEmpty) {
      final whereParts = <String>[];
      final whereArgs = <Object?>[];
      if (effectiveAct != null) {
        whereParts.add('act_code = ?');
        whereArgs.add(effectiveAct);
      }
      if (excludeBnsCompatIds) {
        whereParts.add("NOT (act_code = 'BNS_2023' AND section_number LIKE '%(%')");
      }
      final rows = await _db.query(
        'legal_sections',
        where: whereParts.isEmpty ? null : whereParts.join(' AND '),
        whereArgs: whereArgs.isEmpty ? null : whereArgs,
        orderBy: 'act_code ASC, section_sort_key ASC',
        limit: limit,
      );
      return rows.map(LegalSection.fromMap).toList();
    }

    // Try FTS5 first when keyword search is present (falls back safely to LIKE on older/production DBs)
    if (parsed.keywords.isNotEmpty && !parsed.hasSectionNumber) {
      try {
        final ftsToken = parsed.keywords
            .replaceAll(RegExp(r'[^a-zA-Z0-9\s]'), ' ')
            .trim()
            .split(RegExp(r'\s+'))
            .where((t) => t.isNotEmpty)
            .map((t) => '$t*')
            .join(' ');
        if (ftsToken.isNotEmpty) {
          final actClause = effectiveAct != null ? ' AND s.act_code = ?' : '';
          final compatClause = excludeBnsCompatIds
              ? " AND NOT (s.act_code = 'BNS_2023' AND s.section_number LIKE '%(%')"
              : '';
          final ftsArgs = <Object?>[ftsToken, if (effectiveAct != null) effectiveAct, limit];
          final ftsRows = await _db.rawQuery(
            'SELECT s.* FROM legal_sections_fts f '
            'JOIN legal_sections s ON s.rowid = f.rowid '
            'WHERE legal_sections_fts MATCH ?$actClause$compatClause '
            'ORDER BY rank LIMIT ?',
            ftsArgs,
          );
          if (ftsRows.isNotEmpty) {
            return ftsRows.map(LegalSection.fromMap).toList();
          }
        }
      } catch (_) {
        // Fallback to LIKE search below if FTS5 table is absent (e.g. production DB) or unsupported
      }
    }

    final whereClauses = <String>[];
    final args = <Object?>[];

    if (effectiveAct != null) {
      whereClauses.add('act_code = ?');
      args.add(effectiveAct);
    }

    if (excludeBnsCompatIds && !parsed.hasSectionNumber) {
      whereClauses.add("NOT (act_code = 'BNS_2023' AND section_number LIKE '%(%')");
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
        'short_explanation_en LIKE ? OR short_explanation_hi LIKE ? OR '
        'legal_text_en LIKE ? OR legal_text_hi LIKE ?)',
      );
      args.addAll([like, like, like, like, like, like, like, like]);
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

  Future<List<LegalSection>> searchSectionsByFts5(
    String ftsQuery, {
    int limit = 12,
  }) async {
    if (ftsQuery.trim().isEmpty) return const [];
    try {
      final rows = await _db.rawQuery(
        'SELECT s.* FROM legal_sections_fts f '
        'JOIN legal_sections s ON s.rowid = f.rowid '
        'WHERE legal_sections_fts MATCH ? '
        'ORDER BY bm25(legal_sections_fts) LIMIT ?',
        [ftsQuery, limit],
      );
      return rows.map(LegalSection.fromMap).toList();
    } catch (_) {
      return const [];
    }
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

  Future<List<LegalSubsection>> getSubsectionsForSection(String sectionId) async {
    try {
      final rows = await _db.query(
        'legal_subsections',
        where: 'section_id = ?',
        whereArgs: [sectionId],
      );
      return rows.map(LegalSubsection.fromMap).toList();
    } catch (_) {
      return const [];
    }
  }

  /// Returns all correspondences paired with comparison records for Notable Changes,
  /// scoped strictly to [domain]'s Act pair.
  Future<List<SectionCorrespondence>> getCorrespondencesWithComparisonsPaged({
    LegalDomain domain = LegalDomain.offences,
    MappingType? mappingType,
    int limit = 20,
    int offset = 0,
  }) async {
    final oldAct = domain.oldActCode;
    final newAct = domain.newActCode;
    final whereParts = <String>[
      '(source_act_code IN (?, ?) OR target_act_code IN (?, ?))',
    ];
    final whereArgs = <Object?>[oldAct, newAct, oldAct, newAct];

    if (mappingType != null) {
      whereParts.add('mapping_type = ?');
      whereArgs.add(switch (mappingType) {
        MappingType.oneToOne => 'one_to_one',
        MappingType.oneToMany => 'one_to_many',
        MappingType.manyToOne => 'many_to_one',
        MappingType.partial => 'partial',
        MappingType.noDirectEquivalent => 'no_direct_equivalent',
        MappingType.newProvision => 'new_provision',
      });
    }

    final rows = await _db.query(
      'section_correspondences',
      where: whereParts.join(' AND '),
      whereArgs: whereArgs,
      orderBy: 'id ASC',
      limit: limit,
      offset: offset,
    );

    final results = <SectionCorrespondence>[];
    for (final row in rows) {
      results.add(await _hydrateCorrespondence(row));
    }
    return results;
  }

  Future<List<SectionCorrespondence>> getAllCorrespondencesWithComparisons({
    LegalDomain domain = LegalDomain.offences,
    int limit = 1000,
  }) async {
    final oldAct = domain.oldActCode;
    final newAct = domain.newActCode;
    final secRows = await _db.query(
      'legal_sections',
      where: 'act_code IN (?, ?)',
      whereArgs: [oldAct, newAct],
    );
    final secById = {for (final r in secRows) r['id'] as String: LegalSection.fromMap(r)};
    final compRows = await _db.query('legal_comparisons');
    final compByCorrId = {
      for (final r in compRows) r['correspondence_id'] as String: LegalComparison.fromMap(r),
    };
    final rows = await _db.query(
      'section_correspondences',
      where: 'source_act_code IN (?, ?) OR target_act_code IN (?, ?)',
      whereArgs: [oldAct, newAct, oldAct, newAct],
      limit: limit,
    );
    return rows.map((row) {
      final srcId = row['source_section_id'] as String?;
      final tgtId = row['target_section_id'] as String?;
      final corrId = row['id'] as String;
      return SectionCorrespondence.fromMap(
        row,
        sourceSection: srcId != null ? secById[srcId] : null,
        targetSection: tgtId != null ? secById[tgtId] : null,
        comparison: compByCorrId[corrId],
      );
    }).toList();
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
    final meta = <String, String>{};
    try {
      final metaRows = await _db.query('dataset_meta');
      for (final r in metaRows) {
        meta[r['meta_key'] as String] = r['meta_value'] as String;
      }
    } catch (_) {
      try {
        final metaRows = await _db.query('dataset_metadata');
        for (final r in metaRows) {
          meta[r['key'] as String] = r['value'] as String;
        }
      } catch (_) {}
    }

    Future<int> countQuery(String sql) async {
      try {
        final res = await _db.rawQuery(sql);
        return (res.first.values.first as int?) ?? 0;
      } catch (_) {
        return 0;
      }
    }

    final totalSections = await countQuery('SELECT COUNT(*) FROM legal_sections');
    final verifiedSections = await countQuery("SELECT COUNT(*) FROM legal_sections WHERE verification_status = 'verified'");
    final ipcCount = await countQuery("SELECT COUNT(*) FROM legal_sections WHERE act_code = 'IPC_1860'");
    final bnsCount = await countQuery("SELECT COUNT(*) FROM legal_sections WHERE act_code = 'BNS_2023'");
    final bnsNumberedCount = await countQuery("SELECT COUNT(*) FROM legal_sections WHERE act_code = 'BNS_2023' AND section_number NOT LIKE '%(%'");
    final bnsCompatCount = await countQuery("SELECT COUNT(*) FROM legal_sections WHERE act_code = 'BNS_2023' AND section_number LIKE '%(%'");
    final correspondencesCount = await countQuery('SELECT COUNT(*) FROM section_correspondences');
    final subsectionsCount = await countQuery('SELECT COUNT(*) FROM legal_subsections');
    final repealedCount = await countQuery("SELECT COUNT(*) FROM legal_sections WHERE repeal_status = 'repealed'");
    final unresolvedIpcCount = await countQuery("SELECT COUNT(*) FROM legal_sections WHERE act_code = 'IPC_1860' AND english_verification_status = 'source_unavailable'");

    return DatasetInfo(
      version: meta['dataset_version'] ?? '2026.12.1',
      lastVerifiedAt: meta['last_verified_at'] ?? '',
      totalSections: totalSections,
      verifiedSections: verifiedSections,
      ipcCount: ipcCount,
      bnsCount: bnsCount,
      bnsNumberedCount: bnsNumberedCount,
      bnsCompatCount: bnsCompatCount,
      correspondencesCount: correspondencesCount,
      subsectionsCount: subsectionsCount,
      repealedCount: repealedCount,
      unresolvedIpcCount: unresolvedIpcCount,
    );
  }
}
