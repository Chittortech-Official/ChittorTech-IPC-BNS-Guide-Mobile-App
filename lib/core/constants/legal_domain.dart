import '../l10n/app_strings.dart';

/// Supported criminal law domains in the unified multi-law architecture.
enum LegalDomain {
  offences,
  procedure,
  evidence;

  String get storageKey => name;

  static LegalDomain fromStorageKey(String? raw) {
    return switch (raw) {
      'procedure' => LegalDomain.procedure,
      'evidence' => LegalDomain.evidence,
      _ => LegalDomain.offences,
    };
  }

  static LegalDomain fromActCode(String? actCode) {
    return switch (actCode) {
      'CRPC_1973' || 'BNSS_2023' => LegalDomain.procedure,
      'IEA_1872' || 'BSA_2023' => LegalDomain.evidence,
      _ => LegalDomain.offences,
    };
  }

  static bool isNewActCode(String actCode) =>
      actCode == 'BNS_2023' || actCode == 'BNSS_2023' || actCode == 'BSA_2023';

  static bool isOldActCode(String actCode) =>
      actCode == 'IPC_1860' || actCode == 'CRPC_1973' || actCode == 'IEA_1872';

  String get oldActCode => switch (this) {
        LegalDomain.offences => 'IPC_1860',
        LegalDomain.procedure => 'CRPC_1973',
        LegalDomain.evidence => 'IEA_1872',
      };

  String get newActCode => switch (this) {
        LegalDomain.offences => 'BNS_2023',
        LegalDomain.procedure => 'BNSS_2023',
        LegalDomain.evidence => 'BSA_2023',
      };

  String get oldShort => switch (this) {
        LegalDomain.offences => 'IPC',
        LegalDomain.procedure => 'CrPC',
        LegalDomain.evidence => 'IEA',
      };

  String get newShort => switch (this) {
        LegalDomain.offences => 'BNS',
        LegalDomain.procedure => 'BNSS',
        LegalDomain.evidence => 'BSA',
      };

  String shortLabel(AppLanguage lang) => switch (this) {
        LegalDomain.offences => lang == AppLanguage.hi ? 'अपराध' : 'Offences',
        LegalDomain.procedure => lang == AppLanguage.hi ? 'प्रक्रिया' : 'Procedure',
        LegalDomain.evidence => lang == AppLanguage.hi ? 'साक्ष्य' : 'Evidence',
      };

  String get pairLabel => '$oldShort ↔ $newShort';

  String converterTitle(AppLanguage lang) => lang == AppLanguage.hi
      ? '$oldShort / $newShort परिवर्तक'
      : '$oldShort / $newShort Converter';

  String changesTitle(AppLanguage lang) => lang == AppLanguage.hi
      ? '$oldShort / $newShort बदलाव'
      : '$oldShort / $newShort Changes';

  String situationsTitle(AppLanguage lang) => lang == AppLanguage.hi
      ? '$oldShort / $newShort परिस्थितियाँ'
      : '$oldShort / $newShort Situations';

  String searchHint(AppLanguage lang) => switch (this) {
        LegalDomain.offences => lang == AppLanguage.hi
            ? 'IPC 302, BNS 103, चोरी खोजें...'
            : 'Search IPC 302, BNS 103, Theft...',
        LegalDomain.procedure => lang == AppLanguage.hi
            ? 'CrPC 154, BNSS 173, जमानत खोजें...'
            : 'Search CrPC 154, BNSS 173, Bail...',
        LegalDomain.evidence => lang == AppLanguage.hi
            ? 'IEA 65B, BSA 63, साक्ष्य खोजें...'
            : 'Search IEA 65B, BSA 63, Electronic...',
      };
}

