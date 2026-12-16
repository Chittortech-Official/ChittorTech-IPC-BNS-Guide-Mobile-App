import '../../core/l10n/app_strings.dart';
import 'legal_section.dart';
import 'section_correspondence.dart';

class IncidentKeywordEntry {
  const IncidentKeywordEntry({
    required this.keywordId,
    required this.incidentId,
    required this.keyword,
    required this.normalizedKeyword,
    required this.languageCode,
    required this.keywordType,
    required this.relevanceWeight,
  });

  final String keywordId;
  final String incidentId;
  final String keyword;
  final String normalizedKeyword;
  final String languageCode;
  final String keywordType;
  final int relevanceWeight;

  factory IncidentKeywordEntry.fromMap(Map<String, dynamic> m) {
    return IncidentKeywordEntry(
      keywordId: m['keyword_id'] as String,
      incidentId: m['incident_id'] as String,
      keyword: m['keyword'] as String,
      normalizedKeyword: m['normalized_keyword'] as String,
      languageCode: m['language_code'] as String,
      keywordType: m['keyword_type'] as String,
      relevanceWeight: (m['relevance_weight'] as num).toInt(),
    );
  }
}

class IncidentMappingSpec {
  const IncidentMappingSpec({
    required this.sectionId,
    required this.actCode,
    required this.sectionNumber,
    required this.role,
    required this.verificationStatus,
    required this.sourceReference,
    required this.noteEn,
    required this.noteHi,
  });

  final String sectionId;
  final String actCode;
  final String sectionNumber;
  final String role;
  final String verificationStatus;
  final String sourceReference;
  final String noteEn;
  final String noteHi;

  String localizedNote(AppLanguage lang) => lang == AppLanguage.hi ? noteHi : noteEn;

  String localizedRole(AppLanguage lang) {
    if (lang == AppLanguage.hi) {
      return switch (role) {
        'definition' => 'परिभाषा',
        'punishment' => 'दंड प्रावधान',
        'aggravated' => 'गंभीर / विशेष परिस्थिति',
        'attempt_abetment' => 'प्रयास / दुष्प्रेरण',
        _ => 'संबंधित प्रावधान',
      };
    }
    return switch (role) {
      'definition' => 'Definition',
      'punishment' => 'Punishment',
      'aggravated' => 'Aggravated / Special',
      'attempt_abetment' => 'Attempt / Abetment',
      _ => 'Related Provision',
    };
  }

  factory IncidentMappingSpec.fromMap(Map<String, dynamic> m) {
    return IncidentMappingSpec(
      sectionId: m['section_id'] as String,
      actCode: m['act_code'] as String,
      sectionNumber: m['section_number'] as String,
      role: m['role'] as String,
      verificationStatus: m['verification_status'] as String,
      sourceReference: m['source_reference'] as String,
      noteEn: m['note_en'] as String,
      noteHi: m['note_hi'] as String,
    );
  }
}

class IncidentTopic {
  const IncidentTopic({
    required this.incidentId,
    required this.categoryCode,
    required this.categoryEn,
    required this.categoryHi,
    required this.titleEn,
    required this.titleHi,
    this.specialLawLimitationEn,
    this.specialLawLimitationHi,
    required this.mappings,
  });

  final String incidentId;
  final String categoryCode;
  final String categoryEn;
  final String categoryHi;
  final String titleEn;
  final String titleHi;
  final String? specialLawLimitationEn;
  final String? specialLawLimitationHi;
  final List<IncidentMappingSpec> mappings;

  String localizedCategory(AppLanguage lang) =>
      lang == AppLanguage.hi ? categoryHi : categoryEn;

  String localizedTitle(AppLanguage lang) =>
      lang == AppLanguage.hi ? titleHi : titleEn;

  String? localizedSpecialLawLimitation(AppLanguage lang) =>
      lang == AppLanguage.hi ? specialLawLimitationHi : specialLawLimitationEn;

  factory IncidentTopic.fromMap(Map<String, dynamic> m) {
    final rawMappings = (m['mappings'] as List<dynamic>?) ?? const [];
    return IncidentTopic(
      incidentId: m['incident_id'] as String,
      categoryCode: m['category_code'] as String,
      categoryEn: m['category_en'] as String,
      categoryHi: m['category_hi'] as String,
      titleEn: m['title_en'] as String,
      titleHi: m['title_hi'] as String,
      specialLawLimitationEn: m['special_law_limitation_en'] as String?,
      specialLawLimitationHi: m['special_law_limitation_hi'] as String?,
      mappings: rawMappings
          .map((e) => IncidentMappingSpec.fromMap(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class HydratedIncidentProvision {
  const HydratedIncidentProvision({
    required this.spec,
    required this.section,
    this.primaryCorrespondence,
  });

  final IncidentMappingSpec spec;
  final LegalSection section;
  final SectionCorrespondence? primaryCorrespondence;
}

class IncidentSearchHit {
  const IncidentSearchHit({
    required this.topic,
    required this.matchedKeyword,
    required this.score,
    required this.provisions,
  });

  final IncidentTopic topic;
  final String matchedKeyword;
  final int score;
  final List<HydratedIncidentProvision> provisions;
}

