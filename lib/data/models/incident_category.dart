import '../../core/l10n/app_strings.dart';
import 'legal_section.dart';

class IncidentCategory {
  const IncidentCategory({
    required this.id,
    required this.slug,
    required this.titleEn,
    this.titleHi,
    required this.plainDescriptionEn,
    this.plainDescriptionHi,
    required this.keyElementsEn,
    this.keyElementsHi,
    required this.importantCautionsEn,
    this.importantCautionsHi,
    required this.displayOrder,
    required this.verificationStatus,
    this.lastVerifiedAt,
  });

  final String id;
  final String slug;
  final String titleEn;
  final String? titleHi;
  final String plainDescriptionEn;
  final String? plainDescriptionHi;
  final String keyElementsEn;
  final String? keyElementsHi;
  final String importantCautionsEn;
  final String? importantCautionsHi;
  final int displayOrder;
  final VerificationStatus verificationStatus;
  final String? lastVerifiedAt;

  String localizedTitle(AppLanguage lang) =>
      (lang == AppLanguage.hi && titleHi != null && titleHi!.isNotEmpty) ? titleHi! : titleEn;

  String localizedDescription(AppLanguage lang) =>
      (lang == AppLanguage.hi && plainDescriptionHi != null && plainDescriptionHi!.isNotEmpty)
          ? plainDescriptionHi!
          : plainDescriptionEn;

  String localizedKeyElements(AppLanguage lang) =>
      (lang == AppLanguage.hi && keyElementsHi != null && keyElementsHi!.isNotEmpty)
          ? keyElementsHi!
          : keyElementsEn;

  String localizedCautions(AppLanguage lang) =>
      (lang == AppLanguage.hi && importantCautionsHi != null && importantCautionsHi!.isNotEmpty)
          ? importantCautionsHi!
          : importantCautionsEn;

  factory IncidentCategory.fromMap(Map<String, Object?> map) {
    return IncidentCategory(
      id: map['id'] as String,
      slug: map['slug'] as String,
      titleEn: map['title_en'] as String,
      titleHi: map['title_hi'] as String?,
      plainDescriptionEn: map['plain_description_en'] as String,
      plainDescriptionHi: map['plain_description_hi'] as String?,
      keyElementsEn: map['key_elements_to_review_en'] as String,
      keyElementsHi: map['key_elements_to_review_hi'] as String?,
      importantCautionsEn: map['important_cautions_en'] as String,
      importantCautionsHi: map['important_cautions_hi'] as String?,
      displayOrder: (map['display_order'] as int?) ?? 0,
      verificationStatus: VerificationStatus.fromString(map['verification_status'] as String?),
      lastVerifiedAt: map['last_verified_at'] as String?,
    );
  }
}

class IncidentSectionRef {
  const IncidentSectionRef({
    required this.id,
    required this.incidentId,
    required this.sectionId,
    required this.relevanceNoteEn,
    this.relevanceNoteHi,
    required this.isPrimary,
    required this.displayOrder,
    this.section,
  });

  final String id;
  final String incidentId;
  final String sectionId;
  final String relevanceNoteEn;
  final String? relevanceNoteHi;
  final bool isPrimary;
  final int displayOrder;
  final LegalSection? section;

  String localizedRelevanceNote(AppLanguage lang) =>
      (lang == AppLanguage.hi && relevanceNoteHi != null && relevanceNoteHi!.isNotEmpty)
          ? relevanceNoteHi!
          : relevanceNoteEn;

  factory IncidentSectionRef.fromMap(
    Map<String, Object?> map, {
    LegalSection? section,
  }) {
    return IncidentSectionRef(
      id: map['id'] as String,
      incidentId: map['incident_id'] as String,
      sectionId: map['section_id'] as String,
      relevanceNoteEn: map['relevance_note_en'] as String,
      relevanceNoteHi: map['relevance_note_hi'] as String?,
      isPrimary: ((map['is_primary'] as int?) ?? 0) == 1,
      displayOrder: (map['display_order'] as int?) ?? 0,
      section: section,
    );
  }
}

