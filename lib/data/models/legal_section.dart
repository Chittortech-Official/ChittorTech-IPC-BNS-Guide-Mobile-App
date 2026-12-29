import '../../core/l10n/app_strings.dart';
import '../repositories/ipc_hindi_preview_repository.dart';

enum VerificationStatus {
  verified,
  pendingVerification,
  needsReview;

  static VerificationStatus fromString(String? raw) {
    return switch (raw) {
      'verified' => VerificationStatus.verified,
      'needs_review' => VerificationStatus.needsReview,
      _ => VerificationStatus.pendingVerification,
    };
  }
}

class LegalSection {
  const LegalSection({
    required this.id,
    required this.actCode,
    required this.sectionNumber,
    required this.sectionSortKey,
    this.chapterNumber,
    this.chapterTitleEn,
    this.chapterTitleHi,
    required this.sectionTitleEn,
    this.sectionTitleHi,
    required this.legalTextEn,
    this.legalTextHi,
    this.shortExplanationEn,
    this.shortExplanationHi,
    this.keywordsEn,
    this.keywordsHi,
    this.effectiveDate,
    required this.amendmentVersion,
    this.sourceId,
    required this.sourceUrl,
    this.sourceDocumentId,
    required this.verificationStatus,
    this.lastVerifiedAt,
    this.englishVerificationStatus,
    this.hindiVerificationStatus,
    this.repealStatus,
    this.gapClassification,
    this.amendmentAct,
    this.effectiveFrom,
    this.effectiveTo,
    this.verificationNotes,
    this.punishmentSummary,
    this.punishmentSummaryHi,
    this.cognizable,
    this.cognizableHi,
    this.bailable,
    this.bailableHi,
    this.triableBy,
    this.triableByHi,
  });

  final String id;
  final String actCode;
  final String sectionNumber;
  final String sectionSortKey;
  final String? chapterNumber;
  final String? chapterTitleEn;
  final String? chapterTitleHi;
  final String sectionTitleEn;
  final String? sectionTitleHi;
  final String legalTextEn;
  final String? legalTextHi;
  final String? shortExplanationEn;
  final String? shortExplanationHi;
  final String? keywordsEn;
  final String? keywordsHi;
  final String? effectiveDate;
  final String amendmentVersion;
  final String? sourceId;
  final String sourceUrl;
  final String? sourceDocumentId;
  final VerificationStatus verificationStatus;
  final String? lastVerifiedAt;
  final String? englishVerificationStatus;
  final String? hindiVerificationStatus;
  final String? repealStatus;
  final String? gapClassification;
  final String? amendmentAct;
  final String? effectiveFrom;
  final String? effectiveTo;
  final String? verificationNotes;
  final String? punishmentSummary;
  final String? punishmentSummaryHi;
  final String? cognizable;
  final String? cognizableHi;
  final String? bailable;
  final String? bailableHi;
  final String? triableBy;
  final String? triableByHi;

  bool get isRepealed => repealStatus == 'repealed';
  bool get isCompatibilityId =>
      actCode == 'BNS_2023' && sectionNumber.contains('(');

  String get shortActLabel => switch (actCode) {
        'IPC_1860' => 'IPC',
        'BNS_2023' => 'BNS',
        'CRPC_1973' => 'CrPC',
        'BNSS_2023' => 'BNSS',
        'IEA_1872' => 'IEA',
        'BSA_2023' => 'BSA',
        _ => actCode,
      };

  String get displayCode => '$shortActLabel $sectionNumber';

  String localizedActName(AppLanguage lang) {
    if (lang == AppLanguage.hi) {
      return switch (actCode) {
        'IPC_1860' => 'भारतीय दंड संहिता (IPC)',
        'BNS_2023' => 'भारतीय न्याय संहिता (BNS)',
        'CRPC_1973' => 'दंड प्रक्रिया संहिता (CrPC)',
        'BNSS_2023' => 'भारतीय नागरिक सुरक्षा संहिता (BNSS)',
        'IEA_1872' => 'भारतीय साक्ष्य अधिनियम (IEA)',
        'BSA_2023' => 'भारतीय साक्ष्य अधिनियम (BSA)',
        _ => shortActLabel,
      };
    }
    return shortActLabel;
  }

  String localizedCode(AppLanguage lang) {
    if (lang == AppLanguage.hi) {
      return '$shortActLabel धारा $sectionNumber';
    }
    return displayCode;
  }

  static String _cleanHtmlEntities(String input) {
    if (!input.contains('&')) return input;
    return input
        .replaceAll('&#160;', ' ')
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lsquo;', "'")
        .replaceAll('&rsquo;', "'")
        .replaceAll('&ldquo;', '"')
        .replaceAll('&rdquo;', '"')
        .replaceAll('&ndash;', '–')
        .replaceAll('&mdash;', '—')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
  }

  String localizedTitle(AppLanguage lang) {
    if (lang == AppLanguage.hi &&
        actCode == 'IPC_1860' &&
        IpcHindiPreviewRepository.isEnabled) {
      final preview = IpcHindiPreviewRepository.getBySectionId(id);
      if (preview != null && preview.titleHi.isNotEmpty) {
        return preview.titleHi;
      }
    }
    if (lang == AppLanguage.hi && sectionTitleHi != null && sectionTitleHi!.isNotEmpty) {
      return _cleanHtmlEntities(sectionTitleHi!);
    }
    return _cleanHtmlEntities(sectionTitleEn);
  }

  String localizedText(AppLanguage lang) {
    if (lang == AppLanguage.hi &&
        hindiVerificationStatus != 'source_unavailable' &&
        legalTextHi != null &&
        legalTextHi!.trim().isNotEmpty &&
        !legalTextHi!.startsWith('आधिकारिक हिंदी वैधानिक पाठ उपलब्ध नहीं')) {
      return _cleanHtmlEntities(legalTextHi!);
    }
    if (lang == AppLanguage.hi &&
        actCode == 'IPC_1860' &&
        IpcHindiPreviewRepository.isEnabled) {
      final preview = IpcHindiPreviewRepository.getBySectionId(id);
      if (preview != null) {
        if (preview.hasHindiText) {
          return preview.legalTextHi;
        }
        return '[मूल अंग्रेज़ी वैधानिक पाठ]\n\n${_cleanHtmlEntities(legalTextEn)}';
      }
    }
    return _cleanHtmlEntities(legalTextEn);
  }

  String? localizedExplanation(AppLanguage lang) {
    if (lang == AppLanguage.hi && shortExplanationHi != null && shortExplanationHi!.isNotEmpty) {
      return _cleanHtmlEntities(shortExplanationHi!);
    }
    return shortExplanationEn == null ? null : _cleanHtmlEntities(shortExplanationEn!);
  }

  String? localizedChapterTitle(AppLanguage lang) {
    if (lang == AppLanguage.hi &&
        actCode == 'IPC_1860' &&
        IpcHindiPreviewRepository.isEnabled) {
      final preview = IpcHindiPreviewRepository.getBySectionId(id);
      if (preview != null && preview.chapterTitleHi.isNotEmpty) {
        return preview.chapterTitleHi;
      }
    }
    if (lang == AppLanguage.hi && chapterTitleHi != null && chapterTitleHi!.isNotEmpty) {
      return chapterTitleHi;
    }
    return chapterTitleEn;
  }

  String? localizedPunishment(AppLanguage lang) {
    if (lang == AppLanguage.hi &&
        punishmentSummaryHi != null &&
        punishmentSummaryHi!.trim().isNotEmpty) {
      return _cleanHtmlEntities(punishmentSummaryHi!);
    }
    return punishmentSummary == null ? null : _cleanHtmlEntities(punishmentSummary!);
  }

  String? localizedCognizable(AppLanguage lang) {
    if (lang == AppLanguage.hi &&
        cognizableHi != null &&
        cognizableHi!.trim().isNotEmpty) {
      return _cleanHtmlEntities(cognizableHi!);
    }
    final raw = cognizable?.trim();
    if (raw == null || raw.isEmpty || lang != AppLanguage.hi) return raw;
    final lower = raw.toLowerCase();
    if (lower == 'cognizable') return 'संज्ञेय';
    if (lower == 'non-cognizable') return 'असंज्ञेय';
    if (lower.contains('non-cognizable')) return raw.replaceAll(RegExp('Non-cognizable', caseSensitive: false), 'असंज्ञेय');
    if (lower.contains('cognizable')) return raw.replaceAll(RegExp('Cognizable', caseSensitive: false), 'संज्ञेय');
    return raw;
  }

  String? localizedBailable(AppLanguage lang) {
    if (lang == AppLanguage.hi &&
        bailableHi != null &&
        bailableHi!.trim().isNotEmpty) {
      return _cleanHtmlEntities(bailableHi!);
    }
    final raw = bailable?.trim();
    if (raw == null || raw.isEmpty || lang != AppLanguage.hi) return raw;
    final lower = raw.toLowerCase();
    if (lower == 'bailable') return 'जमानती';
    if (lower == 'non-bailable') return 'गैर-जमानती';
    if (lower.contains('non-bailable')) return raw.replaceAll(RegExp('Non-bailable', caseSensitive: false), 'गैर-जमानती');
    if (lower.contains('bailable')) return raw.replaceAll(RegExp('Bailable', caseSensitive: false), 'जमानती');
    return raw;
  }

  String? localizedTriableBy(AppLanguage lang) {
    if (lang == AppLanguage.hi &&
        triableByHi != null &&
        triableByHi!.trim().isNotEmpty) {
      return _cleanHtmlEntities(triableByHi!);
    }
    final raw = triableBy?.trim();
    if (raw == null || raw.isEmpty || lang != AppLanguage.hi) return raw;
    return raw
        .replaceAll(RegExp('Court of Session', caseSensitive: false), 'सत्र न्यायालय')
        .replaceAll(RegExp('Magistrate of the first class', caseSensitive: false), 'प्रथम श्रेणी मजिस्ट्रेट')
        .replaceAll(RegExp('Any Magistrate', caseSensitive: false), 'कोई भी मजिस्ट्रेट');
  }

  factory LegalSection.fromMap(Map<String, Object?> map) {
    return LegalSection(
      id: map['id'] as String,
      actCode: map['act_code'] as String,
      sectionNumber: map['section_number'] as String,
      sectionSortKey: map['section_sort_key'] as String,
      chapterNumber: map['chapter_number'] as String?,
      chapterTitleEn: map['chapter_title_en'] as String?,
      chapterTitleHi: map['chapter_title_hi'] as String?,
      sectionTitleEn: map['section_title_en'] as String,
      sectionTitleHi: map['section_title_hi'] as String?,
      legalTextEn: map['legal_text_en'] as String,
      legalTextHi: map['legal_text_hi'] as String?,
      shortExplanationEn: map['short_explanation_en'] as String?,
      shortExplanationHi: map['short_explanation_hi'] as String?,
      keywordsEn: map['keywords_en'] as String?,
      keywordsHi: map['keywords_hi'] as String?,
      effectiveDate: map['effective_date'] as String?,
      amendmentVersion: (map['amendment_version'] as String?) ?? 'original',
      sourceId: map['source_id'] as String?,
      sourceUrl: (map['source_url'] as String?) ?? '',
      sourceDocumentId: map['source_document_id'] as String?,
      verificationStatus: VerificationStatus.fromString(map['verification_status'] as String?),
      lastVerifiedAt: map['last_verified_at'] as String?,
      englishVerificationStatus: map['english_verification_status'] as String?,
      hindiVerificationStatus: map['hindi_verification_status'] as String?,
      repealStatus: map['repeal_status'] as String?,
      gapClassification: map['gap_classification'] as String?,
      amendmentAct: map['amendment_act'] as String?,
      effectiveFrom: map['effective_from'] as String?,
      effectiveTo: map['effective_to'] as String?,
      verificationNotes: map['verification_notes'] as String?,
      punishmentSummary: map['punishment_summary'] as String?,
      punishmentSummaryHi: map['punishment_summary_hi'] as String?,
      cognizable: map['cognizable'] as String?,
      cognizableHi: map['cognizable_hi'] as String?,
      bailable: map['bailable'] as String?,
      bailableHi: map['bailable_hi'] as String?,
      triableBy: map['triable_by'] as String?,
      triableByHi: map['triable_by_hi'] as String?,
    );
  }
}

class LegalSubsection {
  const LegalSubsection({
    required this.id,
    required this.sectionId,
    required this.subsectionLabel,
    required this.subsectionTextEn,
  });

  final String id;
  final String sectionId;
  final String subsectionLabel;
  final String subsectionTextEn;

  factory LegalSubsection.fromMap(Map<String, Object?> map) {
    return LegalSubsection(
      id: map['id'] as String,
      sectionId: map['section_id'] as String,
      subsectionLabel: map['subsection_label'] as String,
      subsectionTextEn: map['subsection_text_en'] as String,
    );
  }
}

