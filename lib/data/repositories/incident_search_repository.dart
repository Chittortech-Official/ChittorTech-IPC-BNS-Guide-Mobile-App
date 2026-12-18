import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import '../models/incident_index.dart';
import '../models/legal_section.dart';
import '../models/section_correspondence.dart';
import 'legal_repository.dart';

class _LoadedIncidentIndex {
  _LoadedIncidentIndex({
    required this.topicsById,
    required this.keywords,
  });

  final Map<String, IncidentTopic> topicsById;
  final List<IncidentKeywordEntry> keywords;
}

/// Deterministic offline incident search engine backed by
/// `assets/data/incident_keyword_index.json` + SQLite `LegalRepository`.
class IncidentSearchRepository {
  IncidentSearchRepository(this._legalRepo);

  static const String assetPath = 'assets/data/incident_keyword_index.json';
  final LegalRepository _legalRepo;
  _LoadedIncidentIndex? _cache;
  Future<_LoadedIncidentIndex>? _loadingFuture;

  Future<_LoadedIncidentIndex> _ensureLoaded() {
    if (_cache != null) return Future.value(_cache);
    return _loadingFuture ??= _loadFromAsset();
  }

  Future<_LoadedIncidentIndex> _loadFromAsset() async {
    final raw = await rootBundle.loadString(assetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final topics = ((decoded['incidents'] as List<dynamic>?) ?? const [])
        .map((e) => IncidentTopic.fromMap(e as Map<String, dynamic>))
        .toList();
    final keywords = ((decoded['keywords'] as List<dynamic>?) ?? const [])
        .map((e) => IncidentKeywordEntry.fromMap(e as Map<String, dynamic>))
        .toList();
    _cache = _LoadedIncidentIndex(
      topicsById: {for (final t in topics) t.incidentId: t},
      keywords: keywords,
    );
    return _cache!;
  }

  static String normalize(String input) {
    return input
        .toLowerCase()
        .replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '')
        .replaceAll(RegExp(r'[^\p{L}\p{N}\s()]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static int _levenshtein(String a, String b) {
    if (a == b) return 0;
    if (a.isEmpty) return b.length;
    if (b.isEmpty) return a.length;
    var prev = List<int>.generate(b.length + 1, (j) => j);
    var curr = List<int>.filled(b.length + 1, 0);
    for (var i = 1; i <= a.length; i++) {
      curr[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
        final del = prev[j] + 1;
        final ins = curr[j - 1] + 1;
        final sub = prev[j - 1] + cost;
        curr[j] = del < ins ? (del < sub ? del : sub) : (ins < sub ? ins : sub);
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[b.length];
  }

  /// Dynamic offline autocomplete suggestions from the loaded keyword index.
  Future<List<IncidentKeywordEntry>> suggestKeywords(
    String rawQuery, {
    int limit = 8,
  }) async {
    final q = normalize(rawQuery);
    if (q.length < 2) return const [];
    final idx = await _ensureLoaded();

    final scored = <(IncidentKeywordEntry, int)>[];
    final seenText = <String>{};

    for (final k in idx.keywords) {
      final norm = k.normalizedKeyword;
      int score = 0;
      if (norm == q) {
        score = 1000 + k.relevanceWeight;
      } else if (norm.startsWith(q)) {
        score = 700 + k.relevanceWeight - (norm.length - q.length).clamp(0, 40);
      } else {
        final tokens = norm.split(' ');
        if (tokens.any((t) => t.startsWith(q))) {
          score = 500 + k.relevanceWeight;
        }
      }
      if (score > 0 && seenText.add(norm)) {
        scored.add((k, score));
      }
    }

    scored.sort((a, b) => b.$2.compareTo(a.$2));
    return scored.take(limit).map((e) => e.$1).toList();
  }

  /// Ranked deterministic incident search with SQLite hydration.
  Future<List<IncidentSearchHit>> searchIncidents(
    String rawQuery, {
    int maxTopics = 6,
  }) async {
    final q = normalize(rawQuery);
    if (q.isEmpty) return const [];
    final idx = await _ensureLoaded();
    final qTokens = q.split(' ').where((t) => t.isNotEmpty).toList();

    final bestByIncident = <String, (IncidentKeywordEntry, int)>{};

    for (final k in idx.keywords) {
      final norm = k.normalizedKeyword;
      int rank = 0;

      if (norm == q) {
        // 1 & 2: Exact primary keyword / synonym match
        rank = (k.keywordType == 'primary' ? 10000 : 9500) + k.relevanceWeight;
      } else if (qTokens.length > 1 && norm.contains(q)) {
        // 3: Exact multi-word phrase containment
        rank = 8500 + k.relevanceWeight;
      } else if (norm.startsWith(q)) {
        // 4: Prefix match
        rank = 7500 + k.relevanceWeight - (norm.length - q.length).clamp(0, 60);
      } else if (qTokens.every((qt) => norm.split(' ').any((nt) => nt == qt || (qt.length >= 3 && nt.startsWith(qt))))) {
        // 5: Strong multi-word token match
        rank = 6500 + k.relevanceWeight;
      } else if (q.length >= 4 && (norm.length - q.length).abs() <= 2) {
        // 6: Controlled spelling tolerance
        final maxDist = q.length >= 7 ? 2 : 1;
        final d = _levenshtein(q, norm);
        if (d <= maxDist) {
          rank = 4500 - d * 400 + k.relevanceWeight;
        }
      }

      if (rank > 0) {
        final prev = bestByIncident[k.incidentId];
        if (prev == null || rank > prev.$2) {
          bestByIncident[k.incidentId] = (k, rank);
        }
      }
    }

    if (bestByIncident.isEmpty) return const [];

    final sortedEntries = bestByIncident.entries.toList()
      ..sort((a, b) => b.value.$2.compareTo(a.value.$2));
    final topEntries = sortedEntries.take(maxTopics).toList();

    // Batch-fetch all referenced LegalSections from SQLite in one query
    final neededIds = <String>{};
    for (final e in topEntries) {
      final topic = idx.topicsById[e.key];
      if (topic == null) continue;
      for (final mp in topic.mappings) {
        neededIds.add(mp.sectionId);
      }
    }

    final sections = await _legalRepo.getSectionsByIds(neededIds.toList());
    final secById = <String, LegalSection>{for (final s in sections) s.id: s};

    final hits = <IncidentSearchHit>[];
    for (final e in topEntries) {
      final topic = idx.topicsById[e.key];
      if (topic == null) continue;
      final hydrated = <HydratedIncidentProvision>[];
      for (final mp in topic.mappings) {
        final sec = secById[mp.sectionId];
        if (sec == null) continue;
        final corrs = await _legalRepo.getCorrespondencesForSection(sec.id);
        SectionCorrespondence? primaryCorr = corrs.isNotEmpty ? corrs.first : null;
        hydrated.add(
          HydratedIncidentProvision(
            spec: mp,
            section: sec,
            primaryCorrespondence: primaryCorr,
          ),
        );
      }
      if (hydrated.isNotEmpty) {
        hydrated.sort((a, b) {
          final aBns = a.section.actCode == 'BNS_2023' ? 0 : 1;
          final bBns = b.section.actCode == 'BNS_2023' ? 0 : 1;
          return aBns.compareTo(bBns);
        });
        hits.add(
          IncidentSearchHit(
            topic: topic,
            matchedKeyword: e.value.$1.keyword,
            score: e.value.$2,
            provisions: hydrated,
          ),
        );
      }
    }

    return hits;
  }
}

