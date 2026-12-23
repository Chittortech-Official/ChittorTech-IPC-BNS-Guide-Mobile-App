/// Centralized calendar date formatting utility (DD-MM-YYYY) without timezone-induced day shifts.
class DateFormatter {
  DateFormatter._();

  static final RegExp _isoDatePrefix = RegExp(r'^(\d{4})-(\d{1,2})-(\d{1,2})(?:[T\s].*)?$');
  static final RegExp _dmyPattern = RegExp(r'^(\d{1,2})[/-](\d{1,2})[/-](\d{4})$');
  static final RegExp _monthNamePattern = RegExp(
    r'^([A-Za-z]{3,9})\s+(\d{1,2}),\s*(\d{4})$',
  );

  static const Map<String, int> _months = {
    'jan': 1, 'january': 1,
    'feb': 2, 'february': 2,
    'mar': 3, 'march': 3,
    'apr': 4, 'april': 4,
    'may': 5,
    'jun': 6, 'june': 6,
    'jul': 7, 'july': 7,
    'aug': 8, 'august': 8,
    'sep': 9, 'sept': 9, 'september': 9,
    'oct': 10, 'october': 10,
    'nov': 11, 'november': 11,
    'dec': 12, 'december': 12,
  };

  /// Formats a human-readable date string to `DD/MM/YYYY`.
  /// Preserves non-date status strings (e.g., "Pending full verification") safely.
  static String formatDisplayDate(String? raw, {String fallback = '—'}) {
    if (raw == null) return fallback;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return fallback;

    final isoMatch = _isoDatePrefix.firstMatch(trimmed);
    if (isoMatch != null) {
      final year = isoMatch.group(1)!;
      final month = isoMatch.group(2)!.padLeft(2, '0');
      final day = isoMatch.group(3)!.padLeft(2, '0');
      if (_isValidCalendarParts(int.parse(year), int.parse(month), int.parse(day))) {
        return '$day-$month-$year';
      }
      return trimmed;
    }

    final dmyMatch = _dmyPattern.firstMatch(trimmed);
    if (dmyMatch != null) {
      final day = dmyMatch.group(1)!.padLeft(2, '0');
      final month = dmyMatch.group(2)!.padLeft(2, '0');
      final year = dmyMatch.group(3)!;
      if (_isValidCalendarParts(int.parse(year), int.parse(month), int.parse(day))) {
        return '$day-$month-$year';
      }
      return trimmed;
    }

    final monthMatch = _monthNamePattern.firstMatch(trimmed);
    if (monthMatch != null) {
      final monthNum = _months[monthMatch.group(1)!.toLowerCase()];
      final dayNum = int.tryParse(monthMatch.group(2)!);
      final yearNum = int.tryParse(monthMatch.group(3)!);
      if (monthNum != null && dayNum != null && yearNum != null &&
          _isValidCalendarParts(yearNum, monthNum, dayNum)) {
        return '${dayNum.toString().padLeft(2, '0')}-${monthNum.toString().padLeft(2, '0')}-$yearNum';
      }
    }

    return trimmed;
  }

  static bool _isValidCalendarParts(int year, int month, int day) {
    if (month < 1 || month > 12 || day < 1 || day > 31) return false;
    final dt = DateTime.utc(year, month, day);
    return dt.year == year && dt.month == month && dt.day == day;
  }
}

