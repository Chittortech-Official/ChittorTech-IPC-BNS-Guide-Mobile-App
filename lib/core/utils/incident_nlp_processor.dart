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
    'didnt', 'didn', 'wasnt', 'wasn', 'nahi', 'nahin', 'na', 'mat',
    'नहीं', 'मत', 'कोई नहीं',
  };

  static const List<String> _verifiedDictionary = [
    'murder', 'knife', 'theft', 'fraud', 'assault', 'robbery', 'dacoity',
    'cheating', 'forgery', 'kidnapping', 'abduction', 'threat', 'intimidation',
    'trespass', 'damage', 'mischief', 'hurt', 'injury', 'attack', 'cybercrime',
    'rape', 'bail', 'arrest', 'extortion', 'harassment', 'stalking', 'defamation',
    'chaku', 'chori', 'hatya', 'dhokha', 'dhamki', 'marpeet', 'zamanat',
    'हत्या', 'चोरी', 'अपहरण', 'धोखाधड़ी', 'बलात्कार', 'मारपीट', 'जमानत',
    'गिरफ्तारी', 'लूटपाट', 'डकैती', 'चाकू', 'धमकी', 'तलाशी', 'जब्ती',
    'साक्ष्य', 'मानहानि', 'षड्यंत्र', 'छेड़छाड़', 'रिमांड', 'चार्जशीट',
  ];

  static const Map<String, List<String>> _ambiguousClarifications = {
    'knife': [
      'Threat or intimidation',
      'Physical injury or hurt',
      'Possession-related query',
      'General legal information',
    ],
    'chaku': [
      'हथियार से धमकी या अभित्रास',
      'चाकू से शारीरिक चोट या गंभीर उपहति',
      'केवल हथियार पास मिलने या बरामदगी की स्थिति',
    ],
    'चाकू': [
      'चाकू दिखाकर धमकी देना',
      'चाकू से चोट या हमला करना',
      'केवल हथियार पास मिलना',
    ],
    'मृत्यु': [
      'साशय हत्या या गैर-इरादतन हत्या',
      'लापरवाही या दुर्घटना से मृत्यु',
      'अस्वाभाविक मृत्यु / मृत्युकालिक जांच (BNSS 194)',
    ],
    'मौत': [
      'साशय हत्या या गैर-इरादतन हत्या',
      'लापरवाही या अस्पताल दुर्घटना',
      'अस्वाभाविक मृत्यु की जांच (BNSS 194)',
    ],
    'टक्कर': [
      'तेज व लापरवाह वाहन चालन (BNS 281)',
      'चोट या जीवन संकट (BNS 125)',
      'वाहन या संपत्ति क्षति / रिष्टि (BNS 324)',
    ],
    'मोबाइल': [
      'मोबाइल चोरी या झपटमारी',
      'ऑनलाइन / साइबर धोखाधड़ी',
      'इलेक्ट्रॉनिक साक्ष्य या रिकॉर्डिंग (BSA 63)',
    ],
    'mobile': [
      'मोबाइल चोरी या झपटमारी',
      'ऑनलाइन / साइबर धोखाधड़ी',
      'इलेक्ट्रॉनिक साक्ष्य या रिकॉर्डिंग (BSA 63)',
    ],
    'जमीन': [
      'संपत्ति पर आपराधिक अतिचार (BNS 329)',
      'दीवानी स्वामित्व विवाद या BNSS 164 शांति प्रक्रिया',
      'जाली दस्तावेज या धोखाधड़ी से विक्रय',
    ],
    'विवाद': [
      'दीवानी / लेन-देन विवाद बनाम धोखाधड़ी',
      'शांति भंग या मारपीट की आशंका',
      'संपत्ति अतिचार या कब्जा विवाद',
    ],
    'property': [
      'Criminal trespass',
      'Mischief / property damage',
      'Theft or misappropriation',
    ],
    'झगड़ा': [
      'सार्वजनिक स्थान पर दंगा या मारपीट (BNS 194 / 115)',
      'केवल गाली-गलौज या आपराधिक धमकी (BNS 351 / 352)',
    ],
    'झगडा': [
      'सार्वजनिक स्थान पर दंगा या मारपीट (BNS 194 / 115)',
      'केवल गाली-गलौज या आपराधिक धमकी (BNS 351 / 352)',
    ],
    'गायब': [
      'संपत्ति की चोरी या आपराधिक दुर्विनियोग (BNS 303 / 314)',
      'दस्तावेज नष्ट करना या गुम दस्तावेज पर द्वितीयक साक्ष्य (BNS 238 / BSA 60)',
    ],
    'घूरा': [
      'पीछा करना (BNS 78) या महिला की लज्जा भंग / अपमान (BNS 79)',
    ],
    'फोटो': [
      'एकांतता भंग / दृश्यरतिकता (BNS 77)',
      'इलेक्ट्रॉनिक अभिलेख एवं साक्ष्य (BSA 63)',
    ],
    'रोका': [
      'सदोष अवरोध या परिरोध (BNS 126 / 127)',
      'पुलिस द्वारा वैधानिक जांच हेतु रोकना (BNSS 35)',
    ],
    'सामान': [
      'संपत्ति की चोरी या छिनैती (BNS 303 / 304)',
      'पुलिस तलाशी व जब्ती प्रक्रिया (BNSS 105)',
    ],
    'कपड़ा': [
      'साक्ष्य विलोपन (BNS 238) या फॉरेंसिक जांच (BSA 39)',
    ],
    'खून': [
      'शारीरिक चोट या हत्या से संबंधित साक्ष्य (BNS 238 / BSA 39)',
    ],
    'दरवाजा': [
      'सदोष परिरोध / अंदर बंद करना (BNS 127)',
      'गृह-अतिचार या सेंधमारी (BNS 329 / 330)',
    ],
    'अस्पताल': [
      'चिकित्सीय लापरवाही (BNS 106)',
      'अस्वाभाविक मृत्यु जांच / पंचनामा (BNSS 194)',
    ],
    'खाता': [
      'ऑनलाइन या वित्तीय धोखाधड़ी (BNS 318)',
      'अवैध संपत्ति / खाता कुर्क प्रक्रिया (BNSS 107)',
    ],
    'गाली': [
      'शांति भंग हेतु अपमान (BNS 352) या धमकी (BNS 351)',
      'मानहानि या महिला अपमान (BNS 356 / 79)',
    ],
    'धुआं': [
      'आग या विस्फोटक से रिष्टि / उपेक्षा (BNS 326 / 287)',
    ],
    'आग': [
      'आग द्वारा रिष्टि या संपत्ति हानि (BNS 326 / 287)',
    ],
    'प्रवेश': [
      'गृह-अतिचार (BNS 329) या पुलिस तलाशी प्रवेश (BNSS 105)',
    ],
    'लौटाए': [
      'आपराधिक न्यासभंग बनाम दीवानी लेन-देन विवाद (BNS 316 / 318)',
    ],
    'पीछे': [
      'पीछा करना (BNS 78) या धमकी / भय उत्पन्न करना (BNS 351)',
    ],
    'रिकॉर्डिंग': [
      'इलेक्ट्रॉनिक साक्ष्य प्रमाणपत्र (BSA 63)',
      'एकांतता भंग / दृश्यरतिकता (BNS 77)',
    ],
    'बच्चा': [
      'व्यपहरण या गुमशुदा रिपोर्ट (BNS 137 / BNSS 173)',
    ],
    'हथियार': [
      'खतरनाक हथियार से धमकी या चोट (BNS 118 / 351 / 189)',
    ],
    'डेटा': [
      'आपराधिक न्यासभंग / डेटा चोरी (BNS 316 / 303 / BSA 63)',
    ],
    'कमेंट': [
      'मानहानि (BNS 356), वैमनस्य (BNS 196) या लज्जा भंग (BNS 79)',
    ],
    'नुकसान': [
      'रिष्टि / संपत्ति को नुकसान (BNS 324 / IPC 425 / 427)',
    ],
    'gir': [
      'चोरी बनाम गुम संपत्ति का दुर्विनियोग (BNS 303 / 314)',
    ],
    'police': [
      'गिरफ्तारी या हाजिरी नोटिस / समन (BNSS 35 / 63)',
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

  /// Splits multi-line or multi-offence complaints into independent clauses.
  static List<String> splitClauses(String raw) {
    return raw
        .split(RegExp(r'[\.\n;,।|]+|\b(?:and|but|aur|lekin|par)\b|(?:^|\s)(?:और|लेकिन|परंतु|किंतु|तथा|एवं)(?:\s|$)', caseSensitive: false))
        .map((c) => c.trim())
        .where((c) => c.isNotEmpty)
        .toList();
  }

  /// Phrases where Hindi/Hinglish "नहीं/nahi" denotes unlawful denial/refusal
  /// (e.g. "एफआईआर दर्ज नहीं की", "पैसे नहीं लौटाए", "निकलने नहीं दिया"),
  /// rather than asserting that no offence took place.
  static final RegExp _denialOffenceRe = RegExp(
    r'(?:दर्ज\s+नहीं|लिखी\s+नहीं|नहीं\s+हुई|नहीं\s+हुआ|लौटाए?\s+नहीं|नहीं\s+लौटा|वापस\s+नहीं|निकलने\s+नहीं|आने\s+नहीं|जाने\s+नहीं|दरवाजा\s+बंद|darj\s+nahi|darj\s+nahin|nahi\s+likhi|nahi\s+hui|fir\s+.*\bnahi\b)',
    caseSensitive: false,
  );

  /// Analyzes a query into active vs. negated terms, fuzzy corrections, and clarifications.
  static IncidentAnalysis analyze(String rawQuery) {
    final clauses = splitClauses(rawQuery);
    final activeTerms = <String>{};
    final negatedTerms = <String>{};
    final corrections = <FuzzyCorrection>[];
    final clarifications = <String>{};
    var hasNegation = false;

    for (final clause in clauses) {
      final normClause = IncidentQueryNormalizer.normalizeDevanagari(clause);
      final rawTokens = normClause
          .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}\s]+', unicode: true), ' ')
          .trim()
          .split(RegExp(r'\s+'))
          .where((t) => t.isNotEmpty)
          .toList();

      final isUnlawfulDenial = _denialOffenceRe.hasMatch(normClause);
      final clauseNegated = !isUnlawfulDenial && rawTokens.any(_negationWords.contains);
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

