import '../../core/constants/legal_domain.dart';
import '../../core/l10n/app_strings.dart';
import 'legal_section.dart';

enum MappingType {
  oneToOne,
  oneToMany,
  manyToOne,
  partial,
  noDirectEquivalent,
  newProvision;

  static MappingType fromString(String raw) {
    return switch (raw) {
      'one_to_one' => MappingType.oneToOne,
      'one_to_many' => MappingType.oneToMany,
      'many_to_one' => MappingType.manyToOne,
      'partial' => MappingType.partial,
      'no_direct_equivalent' => MappingType.noDirectEquivalent,
      'new_provision' => MappingType.newProvision,
      _ => MappingType.partial,
    };
  }

  String label(AppLanguage lang) {
    return switch (this) {
      MappingType.oneToOne => lang == AppLanguage.hi ? '1:1 समतुल्य' : '1:1 Direct',
      MappingType.oneToMany => lang == AppLanguage.hi ? '1:N विभाजित' : '1:N Split',
      MappingType.manyToOne => lang == AppLanguage.hi ? 'N:1 समेकित' : 'N:1 Merged',
      MappingType.partial => lang == AppLanguage.hi ? 'आंशिक मैपिंग' : 'Partial Mapping',
      MappingType.noDirectEquivalent => lang == AppLanguage.hi ? 'कोई सीधा समतुल्य नहीं' : 'No Direct Equivalent',
      MappingType.newProvision => lang == AppLanguage.hi ? 'नया प्रावधान' : 'New Provision',
    };
  }
}

class SectionCorrespondence {
  const SectionCorrespondence({
    required this.id,
    this.sourceSectionId,
    this.targetSectionId,
    required this.sourceActCode,
    required this.targetActCode,
    required this.mappingType,
    required this.mappingExplanationEn,
    this.mappingExplanationHi,
    required this.sourceEvidence,
    this.sourceId,
    required this.reviewStatus,
    this.lastVerifiedAt,
    this.sourceSection,
    this.targetSection,
    this.comparison,
    this.clauseComparisonStatus,
    this.proceduralVerificationStatus,
    this.humanApprovalStatus,
  });

  final String id;
  final String? sourceSectionId;
  final String? targetSectionId;
  final String sourceActCode;
  final String targetActCode;
  final MappingType mappingType;
  final String mappingExplanationEn;
  final String? mappingExplanationHi;
  final String sourceEvidence;
  final String? sourceId;
  final VerificationStatus reviewStatus;
  final String? lastVerifiedAt;

  final LegalSection? sourceSection;
  final LegalSection? targetSection;
  final LegalComparison? comparison;
  final String? clauseComparisonStatus;
  final String? proceduralVerificationStatus;
  final String? humanApprovalStatus;

  /// Returns the new-law section (BNS 2023 / BNSS 2023 / BSA 2023), if present.
  LegalSection? get currentLawSection {
    if (targetSection != null && LegalDomain.isNewActCode(targetSection!.actCode)) {
      return targetSection;
    }
    if (sourceSection != null && LegalDomain.isNewActCode(sourceSection!.actCode)) {
      return sourceSection;
    }
    return LegalDomain.isNewActCode(targetActCode) ? targetSection : sourceSection;
  }

  /// Returns the previous-law section (IPC 1860 / CrPC 1973 / IEA 1872), if present.
  LegalSection? get previousLawSection {
    if (sourceSection != null && LegalDomain.isOldActCode(sourceSection!.actCode)) {
      return sourceSection;
    }
    if (targetSection != null && LegalDomain.isOldActCode(targetSection!.actCode)) {
      return targetSection;
    }
    return LegalDomain.isOldActCode(sourceActCode) ? sourceSection : targetSection;
  }

  /// Backward-compatible alias for [currentLawSection].
  LegalSection? get bnsSection => currentLawSection;

  /// Backward-compatible alias for [previousLawSection].
  LegalSection? get ipcSection => previousLawSection;

  String localizedExplanation(AppLanguage lang) {
    if (lang == AppLanguage.hi &&
        mappingExplanationHi != null &&
        mappingExplanationHi!.isNotEmpty) {
      return mappingExplanationHi!;
    }
    return mappingExplanationEn;
  }

  factory SectionCorrespondence.fromMap(
    Map<String, Object?> map, {
    LegalSection? sourceSection,
    LegalSection? targetSection,
    LegalComparison? comparison,
  }) {
    return SectionCorrespondence(
      id: map['id'] as String,
      sourceSectionId: map['source_section_id'] as String?,
      targetSectionId: map['target_section_id'] as String?,
      sourceActCode: (map['source_act_code'] as String?) ?? 'IPC_1860',
      targetActCode: (map['target_act_code'] as String?) ?? 'BNS_2023',
      mappingType: MappingType.fromString(map['mapping_type'] as String),
      mappingExplanationEn: (map['mapping_explanation_en'] as String?) ?? '',
      mappingExplanationHi: map['mapping_explanation_hi'] as String?,
      sourceEvidence: (map['source_evidence'] as String?) ?? '',
      sourceId: map['source_id'] as String?,
      reviewStatus: VerificationStatus.fromString(map['review_status'] as String?),
      lastVerifiedAt: map['last_verified_at'] as String?,
      sourceSection: sourceSection,
      targetSection: targetSection,
      comparison: comparison,
      clauseComparisonStatus: map['clause_comparison_status'] as String?,
      proceduralVerificationStatus: map['procedural_verification_status'] as String?,
      humanApprovalStatus: map['human_approval_status'] as String?,
    );
  }
}

class LegalComparison {
  const LegalComparison({
    required this.id,
    required this.correspondenceId,
    this.previousProvisionSummaryEn,
    this.previousProvisionSummaryHi,
    this.newProvisionSummaryEn,
    this.newProvisionSummaryHi,
    this.wordingChangesEn,
    this.wordingChangesHi,
    this.punishmentChangesEn,
    this.punishmentChangesHi,
    this.importantExceptionsEn,
    this.importantExceptionsHi,
    this.scopeChangesEn,
    this.scopeChangesHi,
    required this.completenessStatus,
    required this.verificationStatus,
    this.sourceId,
    this.lastVerifiedAt,
  });

  final String id;
  final String correspondenceId;
  final String? previousProvisionSummaryEn;
  final String? previousProvisionSummaryHi;
  final String? newProvisionSummaryEn;
  final String? newProvisionSummaryHi;
  final String? wordingChangesEn;
  final String? wordingChangesHi;
  final String? punishmentChangesEn;
  final String? punishmentChangesHi;
  final String? importantExceptionsEn;
  final String? importantExceptionsHi;
  final String? scopeChangesEn;
  final String? scopeChangesHi;
  final String completenessStatus; // 'complete', 'partial', 'pending_verification'
  final VerificationStatus verificationStatus;
  final String? sourceId;
  final String? lastVerifiedAt;

  bool get isVerified => verificationStatus == VerificationStatus.verified;

  String? _pick(AppLanguage lang, String? en, String? hi) {
    if (lang == AppLanguage.hi && hi != null && hi.isNotEmpty) return hi;
    return en;
  }

  String? previousSummary(AppLanguage lang) => _pick(lang, previousProvisionSummaryEn, previousProvisionSummaryHi);
  String? newSummary(AppLanguage lang) => _pick(lang, newProvisionSummaryEn, newProvisionSummaryHi);
  String? wordingChanges(AppLanguage lang) => _pick(lang, wordingChangesEn, wordingChangesHi);
  String? punishmentChanges(AppLanguage lang) => _pick(lang, punishmentChangesEn, punishmentChangesHi);
  String? importantExceptions(AppLanguage lang) => _pick(lang, importantExceptionsEn, importantExceptionsHi);
  String? scopeChanges(AppLanguage lang) => _pick(lang, scopeChangesEn, scopeChangesHi);

  factory LegalComparison.fromMap(Map<String, Object?> map) {
    return LegalComparison(
      id: map['id'] as String,
      correspondenceId: map['correspondence_id'] as String,
      previousProvisionSummaryEn: map['previous_provision_summary_en'] as String?,
      previousProvisionSummaryHi: map['previous_provision_summary_hi'] as String?,
      newProvisionSummaryEn: map['new_provision_summary_en'] as String?,
      newProvisionSummaryHi: map['new_provision_summary_hi'] as String?,
      wordingChangesEn: map['wording_changes_en'] as String?,
      wordingChangesHi: map['wording_changes_hi'] as String?,
      punishmentChangesEn: map['punishment_changes_en'] as String?,
      punishmentChangesHi: map['punishment_changes_hi'] as String?,
      importantExceptionsEn: map['important_exceptions_en'] as String?,
      importantExceptionsHi: map['important_exceptions_hi'] as String?,
      scopeChangesEn: map['scope_changes_en'] as String?,
      scopeChangesHi: map['scope_changes_hi'] as String?,
      completenessStatus: (map['completeness_status'] as String?) ?? 'pending_verification',
      verificationStatus: VerificationStatus.fromString(map['verification_status'] as String?),
      sourceId: map['source_id'] as String?,
      lastVerifiedAt: map['last_verified_at'] as String?,
    );
  }
}

