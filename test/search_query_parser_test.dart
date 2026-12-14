import 'package:chittortech_police_legal_assistant/core/utils/search_query_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('SearchQueryParser', () {
    test('parses "IPC 302"', () {
      final res = SearchQueryParser.parse('IPC 302');
      expect(res.actFilter, 'IPC_1860');
      expect(res.sectionNumber, '302');
      expect(res.keywords, isEmpty);
    });

    test('parses "Section 420 IPC"', () {
      final res = SearchQueryParser.parse('Section 420 IPC');
      expect(res.actFilter, 'IPC_1860');
      expect(res.sectionNumber, '420');
      expect(res.keywords, isEmpty);
    });

    test('parses "BNS 103(1)"', () {
      final res = SearchQueryParser.parse('BNS 103(1)');
      expect(res.actFilter, 'BNS_2023');
      expect(res.sectionNumber, '103(1)');
    });

    test('parses English and Hindi offence terms', () {
      final en = SearchQueryParser.parse('Criminal intimidation');
      expect(en.actFilter, isNull);
      expect(en.sectionNumber, isNull);
      expect(en.keywords, 'Criminal intimidation');

      final hi = SearchQueryParser.parse('चोरी');
      expect(hi.keywords, 'चोरी');
    });
  });
}

