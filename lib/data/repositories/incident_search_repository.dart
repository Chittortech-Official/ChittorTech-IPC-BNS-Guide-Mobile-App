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
    defaultValue: true,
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
    final rawTopics = ((decoded['incidents'] as List<dynamic>?) ?? const [])
        .map((e) => IncidentTopic.fromMap(e as Map<String, dynamic>))
        .toList();
    final keywords = ((decoded['keywords'] as List<dynamic>?) ?? const [])
        .map((e) {
          final entry = IncidentKeywordEntry.fromMap(e as Map<String, dynamic>);
          return IncidentKeywordEntry(
            keywordId: entry.keywordId,
            incidentId: entry.incidentId,
            keyword: entry.keyword,
            normalizedKeyword: normalize(entry.keyword),
            languageCode: entry.languageCode,
            keywordType: entry.keywordType,
            relevanceWeight: entry.relevanceWeight,
          );
        })
        .toList();

    final topicsById = {for (final t in rawTopics) t.incidentId: t};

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
            final categoryCode = cid.startsWith('evid_')
                ? 'EVIDENCE'
                : (cid.startsWith('proc_') ? 'PROCEDURE' : 'SUBSTANTIVE');
            topicsById[cid] = IncidentTopic.fromMap({
              'incident_id': cid,
              'category_code': categoryCode,
              'category_en': categoryCode == 'EVIDENCE'
                  ? 'Evidence'
                  : (categoryCode == 'PROCEDURE' ? 'Procedure' : 'Offence'),
              'category_hi': categoryCode == 'EVIDENCE'
                  ? 'साक्ष्य'
                  : (categoryCode == 'PROCEDURE' ? 'प्रक्रिया' : 'अपराध'),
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
    final dev = IncidentQueryNormalizer.normalizeDevanagari(input);
    return dev
        .toLowerCase()
        .replaceAll(RegExp(r'[\u200B-\u200D\uFEFF]'), '')
        .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}\s()]', unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static bool _containsWholePhrase(String haystack, String needle) {
    if (needle.isEmpty || haystack.length < needle.length) return false;
    var idx = haystack.indexOf(needle);
    while (idx != -1) {
      final leftOk = idx == 0 || haystack.codeUnitAt(idx - 1) == 32;
      final end = idx + needle.length;
      final rightOk = end == haystack.length || haystack.codeUnitAt(end) == 32;
      if (leftOk && rightOk) return true;
      idx = haystack.indexOf(needle, idx + 1);
    }
    return false;
  }

  static bool _isNoiseToken(String token) {
    if (token.length <= 1) return true;
    const noise = {
      'का', 'की', 'के', 'को', 'ने', 'से', 'में', 'पर', 'है', 'हैं', 'था', 'थे', 'थी',
      'हो', 'गया', 'गई', 'गए', 'किया', 'कर', 'रहा', 'रही', 'रहे', 'और', 'या',
      'एक', 'कोई', 'यह', 'वह', 'इस', 'उस', 'मुझे', 'मेरा', 'मेरी', 'मेरे', 'क्या', 'कैसे',
      'दिया', 'दी', 'दिए', 'लिया', 'ली', 'लिए', 'हुआ', 'हुई', 'हुए', 'गयी',
      'in', 'on', 'of', 'to', 'the', 'a', 'an', 'is', 'was', 'and', 'or', 'for', 'with',
      'ka', 'ki', 'ke', 'ko', 'ne', 'se', 'me', 'mein', 'par', 'hai', 'tha', 'ho', 'gaya',
      'diya', 'liya', 'kar', 'raha', 'aur', 'ek',
    };
    return noise.contains(token);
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
    final clauses = IncidentNlpProcessor.splitClauses(effectiveQuery);
    final searchSegments = <String>[
      q,
      if (effectiveQuery.isNotEmpty && effectiveQuery != q) effectiveQuery,
      for (final c in clauses)
        if (normalize(c).isNotEmpty && normalize(c) != q && normalize(c) != effectiveQuery)
          normalize(c),
    ];
    final qTokenList = qTokens.where((t) => !_isNoiseToken(t)).toList();
    final qTokenSet = qTokenList.toSet();

    for (final seg in searchSegments) {
      final segTokens = seg.split(' ').where((t) => t.isNotEmpty && !_isNoiseToken(t)).toList();
      final isFullQuerySeg = seg == q || seg == effectiveQuery;

      for (final k in idx.keywords) {
        final norm = k.normalizedKeyword;
        if (norm.isEmpty) continue;
        final kTokens = norm.split(' ').where((t) => t.isNotEmpty && !_isNoiseToken(t)).toList();
        int rank = 0;

        if (norm == seg) {
          // 1 & 2: Exact keyword / clause match
          rank = (k.keywordType == 'primary' ? 10000 : 9500) + k.relevanceWeight;
        } else if (segTokens.length > 1 && norm.contains(seg)) {
          // 3: Exact multi-word query inside longer keyword
          rank = 8500 + k.relevanceWeight;
        } else if (norm.length >= 4 && !_isNoiseToken(norm) && _containsWholePhrase(seg, norm)) {
          // 3b: Multi-word / contentful keyword phrase inside longer narrative
          final wordCount = norm.split(' ').length;
          rank = (wordCount >= 2 ? 8500 : 7000) + (wordCount * 200).clamp(0, 800) + k.relevanceWeight;
        } else if (isFullQuerySeg && norm.startsWith(seg)) {
          // 4: Prefix match
          rank = 7500 + k.relevanceWeight - (norm.length - seg.length).clamp(0, 60);
        } else if (kTokens.length >= 2 &&
            kTokens.every((kt) => qTokenSet.contains(kt) || qTokenList.any((qt) => qt.length >= 3 && kt.length >= 3 && (qt.startsWith(kt) || kt.startsWith(qt))))) {
          // 5a: All meaningful tokens of multi-word keyword present in query
          rank = 7100 + (kTokens.length * 140).clamp(0, 560) + k.relevanceWeight;
        } else if (segTokens.isNotEmpty &&
            segTokens.every((qt) => norm.split(' ').any((nt) => nt == qt || (qt.length >= 3 && nt.startsWith(qt))))) {
          // 5b: Every token of segment matches keyword tokens
          rank = 6500 + k.relevanceWeight;
        } else if (segTokens.length == 1 &&
            kTokens.length == 1 &&
            seg.length >= 4 &&
            (norm.length - seg.length).abs() <= 2) {
          // 6: Controlled spelling tolerance
          final maxDist = seg.length >= 7 ? 2 : 1;
          final d = _levenshtein(seg, norm);
          if (d <= maxDist) {
            rank = 4800 - d * 450 + k.relevanceWeight;
          }
        }

        if (rank > 0) {
          final prev = bestByIncident[k.incidentId];
          if (prev == null) {
            bestByIncident[k.incidentId] = (k, rank);
          } else if (rank > prev.$2) {
            bestByIncident[k.incidentId] = (k, rank);
          } else if (prev.$1.normalizedKeyword != norm && rank >= 7000) {
            bestByIncident[k.incidentId] = (
              prev.$1,
              (prev.$2 + 250).clamp(0, 10800),
            );
          }
        }
      }
    }

    if (bestByIncident.isEmpty ||
        bestByIncident.values.every((v) => v.$2 < 6800)) {
      // Phase I/II: Expand active (non-negated) terms & stemmed/typo tokens only when no strong phrase hit matched
      final expanded = IncidentQueryNormalizer.expandTokens(effectiveQuery);
      for (final term in expanded) {
        if (_isNoiseToken(term) || term.length < 3) continue;
        for (final k in idx.keywords) {
          final norm = k.normalizedKeyword;
          if (norm == term || norm.split(' ').contains(term)) {
            final rank = (norm == term ? 4200 : 3500) + k.relevanceWeight;
            final prev = bestByIncident[k.incidentId];
            if (prev == null) {
              bestByIncident[k.incidentId] = (k, rank);
            } else if (prev.$1.normalizedKeyword != norm && prev.$2 < 6500) {
              bestByIncident[k.incidentId] = (
                prev.$1,
                (prev.$2 + 450).clamp(0, 6400),
              );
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
    r'(?:^|\s)(weather|forecast|temperature|restaurant|hotel|recipe|cricket|score|movie|song|music|train ticket|flight|मौसम|बारिश|ताजमहल|भोजन|रेसिपी|सब्जी बनाने|बिरयानी|क्रिकेट|मैच का लाइव|लाइव स्कोर|गाने सुनाओ|ताजा फिल्म|ट्रेन टिकट|फ्लाइट कब|अच्छा होटल|अच्छे रेस्टोरेंट|रेस्टोरेंट का पता|बैटरी जल्दी|गर्मी की छुट्टी|स्कूल की|पासपोर्ट बनवाने|आम पन्ना|चाय बनाने की|कुंडली|राशिफल|जोक|शायरी|पिकनिक|mausam|khanay ki recipe|khana banane|chai banane ki recipe|cricket match|cricket score|best hotel|train ticket|flight booking)(?:\s|$)',
    caseSensitive: false,
  );

  static final RegExp _pureNegationRe = RegExp(
    r'^\s*(no|nothing|neither|never|nahi|koi)\b|^(कोई अपराध नहीं|कुछ नहीं हुआ|कोई घटना नहीं|सिर्फ गलतफहमी|झूठी अफवाह|न तो .+ और न ही)|(?:कोई\s+\S+\s+नहीं\s+(?:हुई|हुआ|लगी|मिली|की))|(?:स्वाभाविक मृत्यु थी|केवल गलतफहमी थी)',
    caseSensitive: false,
  );

  bool _shouldAbstain(String rawQuery, IncidentAnalysis analysis) {
    if (analysis.hasNegation && analysis.activeTerms.isEmpty) return true;
    final norm = normalize(rawQuery);
    if (_nonCriminalRe.hasMatch(norm)) return true;
    final hasPositiveDutyOmission = norm.contains('दर्ज नहीं') ||
        norm.contains('नहीं लौटा') ||
        norm.contains('नहीं दिया') ||
        norm.contains('नहीं मिली') ||
        norm.contains('घर नहीं लौटा') ||
        norm.contains('पैसे नहीं') ||
        norm.contains('गारंटी नहीं');
    if (!hasPositiveDutyOmission &&
        _pureNegationRe.hasMatch(norm) &&
        !norm.contains(' but ') &&
        !norm.contains(' however ') &&
        !norm.contains(' लेकिन ')) {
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

    final hits = await searchIncidents(rawQuery, maxTopics: 12);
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
    final bestProcEvidScore = hits
        .where((h) => h.topic.categoryCode == 'PROCEDURE' || h.topic.categoryCode == 'EVIDENCE')
        .fold<int>(0, (m, h) => h.score > m ? h.score : m);
    final bestSubScore = hits
        .where((h) => h.topic.categoryCode != 'PROCEDURE' && h.topic.categoryCode != 'EVIDENCE' && h.topic.categoryCode != 'FTS5')
        .fold<int>(0, (m, h) => h.score > m ? h.score : m);
    final hasSubHit = bestSubScore > 0 &&
        !(bestProcEvidScore >= 7000 &&
            (bestSubScore < 6500 || bestProcEvidScore - bestSubScore >= 800));
    final QueryIntent intent;
    if ((hasProcHit || hasEvidHit) && hasSubHit) {
      intent = QueryIntent.mixed;
    } else if (hasProcHit && !hasEvidHit) {
      intent = QueryIntent.procedure;
    } else if (hasEvidHit && !hasProcHit) {
      intent = QueryIntent.evidence;
    } else if (hasProcHit && hasEvidHit) {
      intent = QueryIntent.procedure;
    } else {
      intent = QueryIntent.substantive;
    }

    final bestById = <String, RankedIncidentProvision>{};
    final endorsementCount = <String, int>{};

    void upsertResult(
      RankedIncidentProvision candidate, {
      required bool countEndorsement,
    }) {
      final sid = candidate.section.id;
      final prev = bestById[sid];
      if (prev == null) {
        bestById[sid] = candidate;
        endorsementCount[sid] = countEndorsement ? 1 : 0;
        return;
      }
      final prevCnt = endorsementCount[sid] ?? 0;
      final newCnt = countEndorsement ? prevCnt + 1 : prevCnt;
      endorsementCount[sid] = newCnt;
      final topBase = candidate.score > prev.score ? candidate.score : prev.score;
      final consensusBonus = newCnt > 1 ? ((newCnt - 1) * 0.025).clamp(0.0, 0.05) : 0.0;
      final mergedScore = (topBase + consensusBonus).clamp(0.0, 1.0);
      final chosenGroup = candidate.group == IncidentResultGroup.mostRelevant
          ? IncidentResultGroup.mostRelevant
          : prev.group;
      bestById[sid] = RankedIncidentProvision(
        section: candidate.section,
        primaryCorrespondence: candidate.primaryCorrespondence ?? prev.primaryCorrespondence,
        group: chosenGroup,
        score: mergedScore,
        matchReasons: {
          ...prev.matchReasons,
          ...candidate.matchReasons,
          if (newCnt > 1) 'Supported by $newCnt legal concepts',
        }.toList(),
      );
    }

    for (final hit in hits) {
      final isDirect = hit.topic.incidentId != 'FTS5_STATUTORY_MATCHES';
      final strongDirect = isDirect && hit.score >= 7000;
      final totalInHit = hit.provisions.length;
      for (var i = 0; i < totalInHit; i++) {
        final p = hit.provisions[i];
        final normBm25 = totalInHit > 0 ? (1.0 - (i / totalInHit)) : 0.5;
        final ranked = IncidentContextualRanker.scoreAndClassify(
          section: p.section,
          primaryCorrespondence: p.primaryCorrespondence,
          isDirectMapping: isDirect,
          normalizedBm25: normBm25,
          analysis: analysis,
          expandedTerms: expandedTerms,
          topicMatchScore: isDirect ? (hit.score / 10000.0).clamp(0.0, 1.0) : 0.0,
          specRole: p.spec.role,
        );
        final isDirectPilotProcEvid = enablePhase2cPilot &&
            (hit.topic.categoryCode == 'PROCEDURE' ||
                hit.topic.categoryCode == 'EVIDENCE') &&
            hit.score >= 7000;
        if (isDirectPilotProcEvid &&
            (intent == QueryIntent.procedure ||
                intent == QueryIntent.evidence)) {
          upsertResult(
            RankedIncidentProvision(
              section: ranked.section,
              primaryCorrespondence: ranked.primaryCorrespondence,
              group: IncidentResultGroup.mostRelevant,
              score: (ranked.score + 0.18).clamp(0.0, 0.96),
              matchReasons: [
                ...ranked.matchReasons,
                'Intent-aligned (${intent.name})',
              ],
            ),
            countEndorsement: strongDirect,
          );
        } else {
          upsertResult(ranked, countEndorsement: strongDirect);
        }
      }
    }

    for (final r in bestById.values) {
      switch (r.group) {
        case IncidentResultGroup.mostRelevant:
          mostRelevant.add(r);
        case IncidentResultGroup.related:
          related.add(r);
        case IncidentResultGroup.procedural:
          procedural.add(r);
        case IncidentResultGroup.evidence:
          evidence.add(r);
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

