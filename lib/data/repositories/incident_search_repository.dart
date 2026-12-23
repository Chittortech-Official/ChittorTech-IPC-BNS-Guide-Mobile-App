import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../../core/utils/incident_contextual_ranker.dart';
import '../../core/utils/incident_nlp_processor.dart';
import '../../core/utils/incident_query_normalizer.dart';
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
  static bool enablePhase2cPilot = const bool.fromEnvironment(
    'ENABLE_PHASE2D_PILOT',
    defaultValue: false,
  );
  final LegalRepository _legalRepo;
  _LoadedIncidentIndex? _cache;
  Future<_LoadedIncidentIndex>? _loadingFuture;

  void resetCacheForTesting() {
    _cache = null;
    _loadingFuture = null;
  }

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

    final topicsById = {for (final t in topics) t.incidentId: t};

    if (enablePhase2cPilot) {
      try {
        final mapRaw = await rootBundle.loadString(
          'assets/data/incident_search/mappings/verified_pilot_mappings.json',
        );
        final mapRoot = jsonDecode(mapRaw) as Map<String, dynamic>;
        final concepts = (mapRoot['concepts'] as Map<String, dynamic>?) ?? const {};
        for (final entry in concepts.entries) {
          final cid = entry.key;
          if (topicsById.containsKey(cid)) continue;
          final acts = ((entry.value as Map<String, dynamic>)['acts'] as List<dynamic>?) ?? const [];
          final mappings = acts
              .map((a) {
                final m = a as Map<String, dynamic>;
                final act = m['act']?.toString() ?? '';
                final sec = m['sec']?.toString() ?? '';
                if (act.isEmpty || sec.isEmpty) return null;
                return {
                  'section_id': '${act}_$sec',
                  'act_code': act,
                  'section_number': sec,
                  'role': cid.startsWith('evid_') ? 'evidence' : 'procedural',
                  'verification_status': 'verified_pilot',
                  'source_reference': 'Phase 2C/2D Verified Pilot',
                  'note_en': 'Verified pilot mapping for $cid',
                  'note_hi': 'सत्यापित पायलट मैपिंग ($cid)',
                };
              })
              .whereType<Map<String, dynamic>>()
              .toList();
          if (mappings.isNotEmpty) {
            topicsById[cid] = IncidentTopic.fromMap({
              'incident_id': cid,
              'category_code': cid.startsWith('evid_') ? 'EVIDENCE' : 'PROCEDURE',
              'category_en': cid.startsWith('evid_') ? 'Evidence' : 'Procedure',
              'category_hi': cid.startsWith('evid_') ? 'साक्ष्य' : 'प्रक्रिया',
              'title_en': cid.replaceAll('_', ' '),
              'title_hi': cid.replaceAll('_', ' '),
              'mappings': mappings,
            });
          }
        }

        final seen = <String>{
          for (final k in keywords) '${k.normalizedKeyword}|${k.incidentId}',
        };
        var kwSeq = 100000;
        for (final fn in ['english.json', 'hindi.json', 'roman_hindi.json', 'hinglish.json', 'regional.json']) {
          final langRaw = await rootBundle.loadString(
            'assets/data/incident_search/languages/$fn',
          );
          final list = jsonDecode(langRaw) as List<dynamic>;
          for (final item in list) {
            final m = item as Map<String, dynamic>;
            final expr = (m['expression'] ?? '').toString().trim();
            final norm = normalize(expr);
            final cid = (m['concept_id'] ?? '').toString();
            final lang = (m['language'] ?? 'en').toString();
            if (norm.isEmpty || !topicsById.containsKey(cid)) continue;
            if (!seen.add('$norm|$cid')) continue;
            keywords.add(IncidentKeywordEntry(
              keywordId: 'p2d_${++kwSeq}',
              incidentId: cid,
              keyword: expr,
              normalizedKeyword: norm,
              languageCode: lang,
              keywordType: 'pilot',
              relevanceWeight: 100,
            ));
          }
        }
      } catch (e, st) {
        debugPrint('[IncidentSearchRepository] Pilot asset load failed: $e\n$st');
        // Keep baseline intact if pilot assets are unavailable.
      }
    }

    _cache = _LoadedIncidentIndex(
      topicsById: topicsById,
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
    final analysis = IncidentNlpProcessor.analyze(rawQuery);
    // If the entire query is negated (e.g., "No injury occurred"), return no offence hits.
    if (analysis.hasNegation && analysis.activeTerms.isEmpty) {
      return const [];
    }
    final effectiveQuery = analysis.activeTerms.isNotEmpty
        ? analysis.activeTerms.join(' ')
        : q;
    final idx = await _ensureLoaded();
    final qTokens = effectiveQuery.split(' ').where((t) => t.isNotEmpty).toList();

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

    if (bestByIncident.isEmpty) {
      // Phase I/II: Expand active (non-negated) fuzzy-corrected terms
      final expanded = IncidentQueryNormalizer.expandTokens(effectiveQuery);
      for (final term in expanded) {
        for (final k in idx.keywords) {
          if (k.normalizedKeyword == term ||
              k.normalizedKeyword.split(' ').contains(term)) {
            final rank = 3500 + k.relevanceWeight;
            final prev = bestByIncident[k.incidentId];
            if (prev == null || rank > prev.$2) {
              bestByIncident[k.incidentId] = (k, rank);
            }
          }
        }
      }
    }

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

    // Phase I: Hybrid FTS5 BM25 fallback/augmentation across all active Acts
    final seenSectionIds = <String>{
      for (final h in hits) ...h.provisions.map((p) => p.section.id),
    };
    final expandedTerms = IncidentQueryNormalizer.expandTokens(effectiveQuery);
    final ftsQuery = IncidentQueryNormalizer.buildSafeFts5Query(expandedTerms);
    if (ftsQuery.isNotEmpty) {
      final ftsSections = await _legalRepo.searchSectionsByFts5(ftsQuery, limit: 12);
      final extraProvisions = <HydratedIncidentProvision>[];
      for (final sec in ftsSections) {
        if (!seenSectionIds.add(sec.id)) continue;
        final corrs = await _legalRepo.getCorrespondencesForSection(sec.id);
        final primaryCorr = corrs.isNotEmpty ? corrs.first : null;
        extraProvisions.add(
          HydratedIncidentProvision(
            spec: IncidentMappingSpec(
              sectionId: sec.id,
              actCode: sec.actCode,
              sectionNumber: sec.sectionNumber,
              role: 'fts5_match',
              verificationStatus: sec.verificationStatus.name,
              sourceReference: sec.sourceUrl,
              noteEn: 'Matched via offline SQLite FTS5 + BM25',
              noteHi: 'ऑफ़लाइन SQLite FTS5 + BM25 द्वारा मिलान',
            ),
            section: sec,
            primaryCorrespondence: primaryCorr,
          ),
        );
      }
      if (extraProvisions.isNotEmpty) {
        hits.add(
          IncidentSearchHit(
            topic: IncidentTopic(
              incidentId: 'FTS5_STATUTORY_MATCHES',
              categoryCode: 'FTS5',
              categoryEn: 'Statutory FTS5',
              categoryHi: 'वैधानिक FTS5',
              titleEn: 'Related Statutory Provisions (Full-Text Search)',
              titleHi: 'संबंधित वैधानिक प्रावधान (पूर्ण-पाठ खोज)',
              mappings: extraProvisions.map((e) => e.spec).toList(),
            ),
            matchedKeyword: rawQuery.trim(),
            score: 2000,
            provisions: extraProvisions,
          ),
        );
      }
    }

    return hits;
  }

  /// Phase III: Contextual, multi-concept, grouped, and explainable search.
  static final RegExp _nonCriminalRe = RegExp(
    r'\b(weather|forecast|temperature|restaurant|hotel|recipe|cricket|score|movie|song|music|train ticket|flight)\b',
    caseSensitive: false,
  );

  static final RegExp _pureNegationRe = RegExp(
    r'^\s*(no|nothing|neither|never|nahi|koi)\b',
    caseSensitive: false,
  );

  bool _shouldAbstain(String rawQuery, IncidentAnalysis analysis) {
    if (analysis.hasNegation && analysis.activeTerms.isEmpty) return true;
    final norm = normalize(rawQuery);
    if (_nonCriminalRe.hasMatch(norm)) return true;
    if (_pureNegationRe.hasMatch(norm) && !norm.contains(' but ') && !norm.contains(' however ')) {
      return true;
    }
    return false;
  }

  Future<GroupedIncidentSearchResult> searchIncidentsGrouped(
    String rawQuery,
  ) async {
    final analysis = IncidentNlpProcessor.analyze(rawQuery);
    if (_shouldAbstain(rawQuery, analysis)) {
      return GroupedIncidentSearchResult(
        mostRelevant: const [],
        related: const [],
        procedural: const [],
        evidence: const [],
        clarifications: analysis.clarifications,
        fuzzyCorrections: analysis.fuzzyCorrections,
      );
    }

    final hits = await searchIncidents(rawQuery, maxTopics: 8);
    final effectiveQuery = analysis.activeTerms.isNotEmpty
        ? analysis.activeTerms.join(' ')
        : rawQuery;
    final expandedTerms = IncidentQueryNormalizer.expandTokens(effectiveQuery);

    final seenIds = <String>{};
    final mostRelevant = <RankedIncidentProvision>[];
    final related = <RankedIncidentProvision>[];
    final procedural = <RankedIncidentProvision>[];
    final evidence = <RankedIncidentProvision>[];

    final hasProcHit = hits.any((h) => h.topic.categoryCode == 'PROCEDURE');
    final hasEvidHit = hits.any((h) => h.topic.categoryCode == 'EVIDENCE');
    final hasSubHit = hits.any((h) =>
        h.topic.categoryCode != 'PROCEDURE' && h.topic.categoryCode != 'EVIDENCE');
    final QueryIntent intent;
    if ((hasProcHit || hasEvidHit) && hasSubHit) {
      intent = QueryIntent.mixed;
    } else if (hasProcHit) {
      intent = QueryIntent.procedure;
    } else if (hasEvidHit) {
      intent = QueryIntent.evidence;
    } else {
      intent = QueryIntent.substantive;
    }

    for (final hit in hits) {
      final isDirect = hit.topic.incidentId != 'FTS5_STATUTORY_MATCHES';
      final totalInHit = hit.provisions.length;
      for (var i = 0; i < totalInHit; i++) {
        final p = hit.provisions[i];
        if (!seenIds.add(p.section.id)) continue;
        final normBm25 = totalInHit > 0 ? (1.0 - (i / totalInHit)) : 0.5;
        final ranked = IncidentContextualRanker.scoreAndClassify(
          section: p.section,
          primaryCorrespondence: p.primaryCorrespondence,
          isDirectMapping: isDirect,
          normalizedBm25: normBm25,
          analysis: analysis,
          expandedTerms: expandedTerms,
        );
        final isDirectPilotProcEvid = enablePhase2cPilot &&
            (hit.topic.categoryCode == 'PROCEDURE' ||
                hit.topic.categoryCode == 'EVIDENCE') &&
            hit.score >= 500;
        if (isDirectPilotProcEvid &&
            (intent == QueryIntent.procedure ||
                intent == QueryIntent.evidence ||
                intent == QueryIntent.mixed)) {
          mostRelevant.add(RankedIncidentProvision(
            section: ranked.section,
            primaryCorrespondence: ranked.primaryCorrespondence,
            group: IncidentResultGroup.mostRelevant,
            score: ranked.score + 0.35,
            matchReasons: [
              ...ranked.matchReasons,
              'Intent-aligned (${intent.name})',
            ],
          ));
        } else {
          switch (ranked.group) {
            case IncidentResultGroup.mostRelevant:
              mostRelevant.add(ranked);
            case IncidentResultGroup.related:
              related.add(ranked);
            case IncidentResultGroup.procedural:
              procedural.add(ranked);
            case IncidentResultGroup.evidence:
              evidence.add(ranked);
          }
        }
      }
    }

    mostRelevant.sort((a, b) => b.score.compareTo(a.score));
    related.sort((a, b) => b.score.compareTo(a.score));
    procedural.sort((a, b) => b.score.compareTo(a.score));
    evidence.sort((a, b) => b.score.compareTo(a.score));

    return GroupedIncidentSearchResult(
      mostRelevant: mostRelevant,
      related: related,
      procedural: procedural,
      evidence: evidence,
      clarifications: analysis.clarifications,
      fuzzyCorrections: analysis.fuzzyCorrections,
    );
  }
}

