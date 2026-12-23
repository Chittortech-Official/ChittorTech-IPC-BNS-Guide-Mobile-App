import '../../data/models/legal_section.dart';
import '../../data/models/section_correspondence.dart';
import 'incident_nlp_processor.dart';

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
  }) {
    var score = 0.0;
    final reasons = <String>[];

    if (isDirectMapping) {
      score += wDirectMapping;
      reasons.add('Direct concept match (pending independent legal review)');
    }

    final titleLower = section.sectionTitleEn.toLowerCase();
    final matchedActive = analysis.activeTerms
        .where((t) => titleLower.contains(t))
        .toList();
    if (matchedActive.isNotEmpty) {
      score += wTitleConcept;
      reasons.add('Matched title: ${matchedActive.take(2).join(', ')}');
    } else {
      final matchedExpanded = expandedTerms
          .where((t) => titleLower.contains(t))
          .toList();
      if (matchedExpanded.isNotEmpty) {
        score += wSynonym;
        reasons.add('Synonym / concept: ${matchedExpanded.take(2).join(', ')}');
      }
    }

    if (normalizedBm25 > 0) {
      score += wBm25Max * normalizedBm25.clamp(0.0, 1.0);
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

    if (analysis.negatedTerms.any((nt) => titleLower.contains(nt))) {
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

