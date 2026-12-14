import 'package:sqflite/sqflite.dart';
import '../local/database_helper.dart';
import '../models/incident_category.dart';
import '../models/legal_section.dart';

class SituationDetail {
  const SituationDetail({
    required this.category,
    required this.references,
  });

  final IncidentCategory category;
  final List<IncidentSectionRef> references;
}

class SituationRepository {
  SituationRepository({Database? legalDb}) : _overrideDb = legalDb;

  final Database? _overrideDb;

  Database get _db => _overrideDb ?? DatabaseHelper.instance.legalDb;

  Future<List<IncidentCategory>> searchSituations(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      final rows = await _db.query(
        'incident_categories',
        orderBy: 'display_order ASC',
      );
      return rows.map(IncidentCategory.fromMap).toList();
    }

    final like = '%$trimmed%';
    final rows = await _db.query(
      'incident_categories',
      where:
          'title_en LIKE ? OR title_hi LIKE ? OR plain_description_en LIKE ? OR plain_description_hi LIKE ?',
      whereArgs: [like, like, like, like],
      orderBy: 'display_order ASC',
    );
    return rows.map(IncidentCategory.fromMap).toList();
  }

  Future<SituationDetail?> getSituationDetail(String incidentId) async {
    final catRows = await _db.query(
      'incident_categories',
      where: 'id = ?',
      whereArgs: [incidentId],
      limit: 1,
    );
    if (catRows.isEmpty) return null;

    final category = IncidentCategory.fromMap(catRows.first);
    final refRows = await _db.query(
      'incident_section_references',
      where: 'incident_id = ?',
      whereArgs: [incidentId],
      orderBy: 'is_primary DESC, display_order ASC',
    );

    final refs = <IncidentSectionRef>[];
    for (final row in refRows) {
      final secId = row['section_id'] as String;
      final secRows = await _db.query(
        'legal_sections',
        where: 'id = ?',
        whereArgs: [secId],
        limit: 1,
      );
      final section = secRows.isNotEmpty ? LegalSection.fromMap(secRows.first) : null;
      refs.add(IncidentSectionRef.fromMap(row, section: section));
    }

    return SituationDetail(category: category, references: refs);
  }
}

