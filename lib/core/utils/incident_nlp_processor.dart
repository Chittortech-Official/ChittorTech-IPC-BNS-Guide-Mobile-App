import 'incident_query_normalizer.dart';

class FuzzyCorrection {
  const FuzzyCorrection({required this.original, required this.corrected});
  final String original;
  final String corrected;
}

class IncidentAnalysis {
  const IncidentAnalysis({
    required this.rawQuery,
    required this.activeTerms,
    required this.negatedTerms,
    required this.fuzzyCorrections,
    required this.clarifications,
    required this.hasNegation,
  });

  final String rawQuery;
  final List<String> activeTerms;
  final List<String> negatedTerms;
  final List<FuzzyCorrection> fuzzyCorrections;
  final List<String> clarifications;
  final bool hasNegation;
}

/// Deterministic Phase II NLP processor: clause splitting, clause-scoped
/// negation detection, Damerau-Levenshtein fuzzy correction, and ambiguity
/// clarification without assuming criminal intent.
class IncidentNlpProcessor {
  IncidentNlpProcessor._();

  static const Set<String> _negationWords = {
    'no', 'not', 'never', 'nothing', 'nobody', 'none', 'neither',
    'didnt', 'didn', 'wasnt', 'wasn', 'nahi', 'nahin', 'na', 'bina', 'mat',
    'नहीं', 'बिना', 'मत', 'कोई नहीं',
  };

  static const List<String> _verifiedDictionary = [
    'murder', 'knife', 'theft', 'fraud', 'assault', 'robbery', 'dacoity',
    'cheating', 'forgery', 'kidnapping', 'abduction', 'threat', 'intimidation',
    'trespass', 'damage', 'mischief', 'hurt', 'injury', 'attack', 'cybercrime',
    'rape', 'bail', 'arrest', 'extortion', 'harassment', 'stalking', 'defamation',
    'chaku', 'chori', 'hatya', 'dhokha', 'dhamki', 'marpeet', 'zamanat',
  ];

  static const Map<String, List<String>> _ambiguousClarifications = {
    'knife': [
      'Threat or intimidation',
      'Physical injury or hurt',
      'Possession-related query',
      'General legal information',
    ],
    'chaku': [
      'Threat or intimidation',
      'Physical injury or hurt',
      'Possession-related query',
      'General legal information',
    ],
    'mobile': [
      'Theft or snatching',
      'Cyber / electronic fraud',
      'Evidence / CDR admissibility',
    ],
    'property': [
      'Criminal trespass',
      'Mischief / property damage',
      'Theft or misappropriation',
    ],
  };

  /// Optimal String Alignment (Damerau-Levenshtein) distance.
  static int damerauLevenshtein(String a, String b) {
    final la = a.length;
    final lb = b.length;
    if (la == 0) return lb;
    if (lb == 0) return la;

    final d = List.generate(la + 1, (_) => List<int>.filled(lb + 1, 0));
    for (var i = 0; i <= la; i++) {
      d[i][0] = i;
    }
    for (var j = 0; j <= lb; j++) {
      d[0][j] = j;
    }

    for (var i = 1; i <= la; i++) {
      for (var j = 1; j <= lb; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        var val = d[i - 1][j] + 1;
        final ins = d[i][j - 1] + 1;
        final sub = d[i - 1][j - 1] + cost;
        if (ins < val) val = ins;
        if (sub < val) val = sub;
        if (i > 1 && j > 1 && a[i - 1] == b[j - 2] && a[i - 2] == b[j - 1]) {
          final trans = d[i - 2][j - 2] + cost;
          if (trans < val) val = trans;
        }
        d[i][j] = val;
      }
    }
    return d[la][lb];
  }

  /// Fuzzy-matches a token against [_verifiedDictionary] with strict length thresholds.
  static String? fuzzyCorrect(String token) {
    if (token.length < 4) return null;
    if (_verifiedDictionary.contains(token)) return null;
    final maxDist = token.length >= 6 ? 2 : 1;
    String? best;
    var bestDist = maxDist + 1;
    for (final dictWord in _verifiedDictionary) {
      if ((dictWord.length - token.length).abs() > maxDist) continue;
      final dist = damerauLevenshtein(token, dictWord);
      if (dist <= maxDist && dist < bestDist) {
        bestDist = dist;
        best = dictWord;
      }
    }
    return best;
  }

  /// Splits multi-line complaints into independent clauses.
  static List<String> splitClauses(String raw) {
    return raw
        .split(RegExp(r'[\.\n;,]+|\b(?:and|but|aur|lekin|par)\b', caseSensitive: false))
        .map((c) => c.trim())
        .where((c) => c.isNotEmpty)
        .toList();
  }

  /// Analyzes a query into active vs. negated terms, fuzzy corrections, and clarifications.
  static IncidentAnalysis analyze(String rawQuery) {
    final clauses = splitClauses(rawQuery);
    final activeTerms = <String>{};
    final negatedTerms = <String>{};
    final corrections = <FuzzyCorrection>[];
    final clarifications = <String>{};
    var hasNegation = false;

    for (final clause in clauses) {
      final rawTokens = clause
          .toLowerCase()
          .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}\s]+', unicode: true), ' ')
          .trim()
          .split(RegExp(r'\s+'))
          .where((t) => t.isNotEmpty)
          .toList();

      final clauseNegated = rawTokens.any(_negationWords.contains);
      if (clauseNegated) hasNegation = true;

      final tokens = IncidentQueryNormalizer.tokenize(clause);
      for (final t in tokens) {
        if (_negationWords.contains(t)) continue;
        final corrected = fuzzyCorrect(t);
        final effective = corrected ?? t;
        if (corrected != null) {
          corrections.add(FuzzyCorrection(original: t, corrected: corrected));
        }

        if (clauseNegated) {
          negatedTerms.add(effective);
        } else {
          activeTerms.add(effective);
          final clar = _ambiguousClarifications[effective];
          if (clar != null) clarifications.addAll(clar);
        }
      }
    }

    return IncidentAnalysis(
      rawQuery: rawQuery,
      activeTerms: activeTerms.toList(),
      negatedTerms: negatedTerms.toList(),
      fuzzyCorrections: corrections,
      clarifications: clarifications.toList(),
      hasNegation: hasNegation,
    );
  }
}

