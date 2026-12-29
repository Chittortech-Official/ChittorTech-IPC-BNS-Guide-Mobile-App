import '../../data/models/legal_section.dart';
import '../../data/models/section_correspondence.dart';
import 'incident_nlp_processor.dart';
import 'incident_query_normalizer.dart';

enum QueryIntent {
  substantive,
  procedure,
  evidence,
  mixed,
  generalInformation,
  ambiguous,
  irrelevant,
}

enum IncidentResultGroup {
  mostRelevant,
  related,
  procedural,
  evidence,
}

class RankedIncidentProvision {
  const RankedIncidentProvision({
    required this.section,
    this.primaryCorrespondence,
    required this.group,
    required this.score,
    required this.matchReasons,
  });

  final LegalSection section;
  final SectionCorrespondence? primaryCorrespondence;
  final IncidentResultGroup group;
  final double score;
  final List<String> matchReasons;
}

class GroupedIncidentSearchResult {
  const GroupedIncidentSearchResult({
    required this.mostRelevant,
    required this.related,
    required this.procedural,
    required this.evidence,
    required this.clarifications,
    required this.fuzzyCorrections,
  });

  final List<RankedIncidentProvision> mostRelevant;
  final List<RankedIncidentProvision> related;
  final List<RankedIncidentProvision> procedural;
  final List<RankedIncidentProvision> evidence;
  final List<String> clarifications;
  final List<FuzzyCorrection> fuzzyCorrections;

  bool get isEmpty =>
      mostRelevant.isEmpty &&
      related.isEmpty &&
      procedural.isEmpty &&
      evidence.isEmpty;

  int get totalCount =>
      mostRelevant.length + related.length + procedural.length + evidence.length;
}

/// Deterministic Phase III contextual ranker with normalized signal weights
/// and explainable match reasons.
class IncidentContextualRanker {
  IncidentContextualRanker._();

  static const double wDirectMapping = 0.40;
  static const double wTitleConcept = 0.25;
  static const double wBm25Max = 0.20;
  static const double wSynonym = 0.10;
  static const double wFuzzy = 0.05;
  static const double wNegationPenalty = -0.30;

  static RankedIncidentProvision scoreAndClassify({
    required LegalSection section,
    SectionCorrespondence? primaryCorrespondence,
    required bool isDirectMapping,
    required double normalizedBm25,
    required IncidentAnalysis analysis,
    required List<String> expandedTerms,
    double topicMatchScore = 0.0,
    String specRole = '',
  }) {
    var score = 0.0;
    final reasons = <String>[];

    if (isDirectMapping) {
      score += 0.10;
      reasons.add('Direct concept match');
      if (topicMatchScore > 0) {
        score += 0.55 * topicMatchScore.clamp(0.0, 1.0);
      }
      if (specRole == 'punishment') {
        score += 0.012;
      }
    }
    if (section.actCode == 'BNS_2023' ||
        section.actCode == 'BNSS_2023' ||
        section.actCode == 'BSA_2023') {
      score += 0.020;
    }

    final titleEn = section.sectionTitleEn.toLowerCase();
    final titleHi = IncidentQueryNormalizer.normalizeDevanagari(
      (section.sectionTitleHi ?? '').toLowerCase(),
    ).replaceAll('डकै ती', 'डकैती').replaceAll('आपराधिक', 'अपराधिक');
    final titleCombined = '$titleEn $titleHi';

    final matchedActive = analysis.activeTerms
        .where((t) => t.length >= 2 && titleCombined.contains(t))
        .toList();
    final matchedExpanded = expandedTerms
        .where((t) => t.length >= 2 && titleCombined.contains(t))
        .toList();

    final titleWordsEn = titleEn
        .replaceAll(RegExp(r'[^a-z0-9\s]+'), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 3 && w != 'for' && w != 'and' && w != 'the' && w != 'change')
        .toList();
    final titleWordsHi = titleHi
        .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}\s]+', unicode: true), ' ')
        .split(RegExp(r'\s+'))
        .where((w) => w.length >= 2 && w != 'के' && w != 'लिए' && w != 'में' && w != 'करना' && w != 'का' && w != 'की')
        .toList();

    final distinctMatches = <String>{...matchedActive, ...matchedExpanded}.length;
    final enWordHits = titleWordsEn.where((w) => matchedActive.any((m) => w.contains(m) || m.contains(w)) || matchedExpanded.any((m) => w.contains(m) || m.contains(w))).length;
    final hiWordHits = titleWordsHi.where((w) => matchedActive.any((m) => w.contains(m) || m.contains(w)) || matchedExpanded.any((m) => w.contains(m) || m.contains(w))).length;
    final enCov = titleWordsEn.isEmpty ? 0.0 : (enWordHits / titleWordsEn.length).clamp(0.0, 1.0);
    final hiCov = titleWordsHi.isEmpty ? 0.0 : (hiWordHits / titleWordsHi.length).clamp(0.0, 1.0);
    final bestCov = enCov > hiCov ? enCov : hiCov;

    if (matchedActive.isNotEmpty) {
      score += 0.04 + (0.025 * distinctMatches).clamp(0.0, 0.075) + (0.04 * bestCov);
      reasons.add('Matched title: ${matchedActive.take(2).join(', ')}');
    } else if (matchedExpanded.isNotEmpty) {
      score += 0.03 + (0.02 * matchedExpanded.length).clamp(0.0, 0.06) + (0.035 * bestCov);
      reasons.add('Synonym / concept: ${matchedExpanded.take(2).join(', ')}');
    }

    if (normalizedBm25 > 0) {
      score += 0.025 * normalizedBm25.clamp(0.0, 1.0);
      if (reasons.isEmpty) {
        reasons.add('Matched statutory text (FTS5)');
      }
    }

    if (analysis.fuzzyCorrections.isNotEmpty && matchedActive.isEmpty) {
      score += wFuzzy;
      reasons.add(
        'Fuzzy match: ${analysis.fuzzyCorrections.first.original} → ${analysis.fuzzyCorrections.first.corrected}',
      );
    }

    if (analysis.negatedTerms.any((nt) => titleCombined.contains(nt))) {
      score += wNegationPenalty;
    }

    final act = section.actCode;
    final IncidentResultGroup group;
    if (act == 'CRPC_1973' || act == 'BNSS_2023') {
      group = IncidentResultGroup.procedural;
    } else if (act == 'IEA_1872' || act == 'BSA_2023') {
      group = IncidentResultGroup.evidence;
    } else if (score >= 0.35 || isDirectMapping) {
      group = IncidentResultGroup.mostRelevant;
    } else {
      group = IncidentResultGroup.related;
    }

    return RankedIncidentProvision(
      section: section,
      primaryCorrespondence: primaryCorrespondence,
      group: group,
      score: score.clamp(0.0, 1.0),
      matchReasons: reasons.isEmpty ? const ['Related statutory provision'] : reasons,
    );
  }
}

