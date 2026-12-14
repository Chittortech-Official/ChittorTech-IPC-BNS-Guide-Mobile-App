/// Parsed representation of a user's legal search query.
class ParsedLegalQuery {
  const ParsedLegalQuery({
    required this.raw,
    this.actFilter,
    this.sectionNumber,
    required this.keywords,
  });

  final String raw;
  final String? actFilter; // e.g. 'IPC_1860', 'BNS_2023'
  final String? sectionNumber; // e.g. '302', '103(1)', '3(5)'
  final String keywords;

  bool get hasSectionNumber => sectionNumber != null && sectionNumber!.isNotEmpty;
}

/// Parses natural police queries such as:
/// - "IPC 302"
/// - "Section 420 IPC"
/// - "BNS 103(1)"
/// - "302"
/// - "Murder" / "चोरी"
class SearchQueryParser {
  SearchQueryParser._();

  static final RegExp _actRegex = RegExp(
    r'\b(ipc|bns|crpc|bnss|iea|bsa)\b',
    caseSensitive: false,
  );

  static final RegExp _sectionWordRegex = RegExp(
    r'\b(section|sec|s\.|धारा)\b',
    caseSensitive: false,
  );

  static final RegExp _sectionNumRegex = RegExp(
    r'\b(\d+[a-zA-Z]?(?:\(\d+[a-zA-Z]?\))?)(?=\s|$)',
  );

  static ParsedLegalQuery parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) {
      return const ParsedLegalQuery(raw: '', keywords: '');
    }

    String? actFilter;
    final actMatch = _actRegex.firstMatch(trimmed);
    if (actMatch != null) {
      final token = actMatch.group(1)!.toUpperCase();
      actFilter = switch (token) {
        'IPC' => 'IPC_1860',
        'BNS' => 'BNS_2023',
        'CRPC' => 'CRPC_1973',
        'BNSS' => 'BNSS_2023',
        'IEA' => 'IEA_1872',
        'BSA' => 'BSA_2023',
        _ => null,
      };
    }

    var remainder = trimmed
        .replaceAll(_actRegex, ' ')
        .replaceAll(_sectionWordRegex, ' ')
        .trim();

    String? sectionNumber;
    final numMatch = _sectionNumRegex.firstMatch(remainder);
    if (numMatch != null) {
      sectionNumber = numMatch.group(1)!.toUpperCase();
      remainder = remainder.replaceFirst(numMatch.group(0)!, ' ').trim();
    }

    final keywords = remainder.replaceAll(RegExp(r'\s+'), ' ').trim();

    return ParsedLegalQuery(
      raw: trimmed,
      actFilter: actFilter,
      sectionNumber: sectionNumber,
      keywords: keywords,
    );
  }
}

