import 'package:chittortech_police_legal_assistant/core/utils/date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('DateFormatter formats ISO dates to DD/MM/YYYY without timezone shift', () {
    expect(DateFormatter.formatDisplayDate('2026-12-14'), '14/12/2026');
    expect(DateFormatter.formatDisplayDate('2024-07-01'), '01/07/2024');
    expect(DateFormatter.formatDisplayDate('1862-01-01'), '01/01/1862');
    expect(DateFormatter.formatDisplayDate('2026-12-14T23:59:59Z'), '14/12/2026');
  });

  test('DateFormatter formats month-name dates and existing DD/MM/YYYY safely', () {
    expect(DateFormatter.formatDisplayDate('Dec 14, 2026'), '14/12/2026');
    expect(DateFormatter.formatDisplayDate('1/7/2024'), '01/07/2024');
  });

  test('DateFormatter handles null, empty, and non-date status strings safely', () {
    expect(DateFormatter.formatDisplayDate(null), '—');
    expect(DateFormatter.formatDisplayDate(''), '—');
    expect(
      DateFormatter.formatDisplayDate('Pending full verification'),
      'Pending full verification',
    );
  });
}

