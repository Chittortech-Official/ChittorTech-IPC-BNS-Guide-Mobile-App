/// Deterministic query normalizer, Hinglish/Hindi mapper, verified synonym
/// expander, and safe SQLite FTS5 query builder for Incident Search.
class IncidentQueryNormalizer {
  IncidentQueryNormalizer._();

  /// Normalizes Devanagari nukta, chandrabindu, and common phonetic spelling variants.
  static String normalizeDevanagari(String input) {
    final s = input
        .toLowerCase()
        .replaceAll('\u200B', '')
        .replaceAll('\u200C', '')
        .replaceAll('\u200D', '')
        .replaceAll('\uFEFF', '')
        .replaceAll('\u093C', '') // strip Devanagari nukta (क़->क, ज़->ज, फ़->फ, ड़->ड)
        .replaceAll('\u0901', '\u0902'); // fold chandrabindu -> anusvara
    return s
        .replaceAll('सी सी टी वी', 'सीसीटीवी')
        .replaceAll('सी सी टी वी ', 'सीसीटीवी ')
        .replaceAll('एस आई टी', 'एसआईटी')
        .replaceAll('एफ आई आर', 'एफआईआर')
        .replaceAll('ई एफ आई आर', 'ईएफआईआर')
        .replaceAll('ई एफआईआर', 'ईएफआईआर')
        .replaceAll('ओ टी पी', 'ओटीपी')
        .replaceAll('बलातकार', 'बलात्कार')
        .replaceAll('लगाणा', 'लगाना')
        .replaceAll('जमानत', 'जमानत')
        .replaceAll('गिरफतार', 'गिरफ्तार')
        .replaceAll('नकली ', 'नकली ')
        .replaceAll('अफहरण', 'अपहरण')
        .replaceAll('अपहरन', 'अपहरण')
        .replaceAll('धोकाधडी', 'धोखाधड़ी')
        .replaceAll('धोखाधडी', 'धोखाधड़ी')
        .replaceAll('धोका', 'धोखा')
        .replaceAll('गिरफतारी', 'गिरफ्तारी')
        .replaceAll('मारपिट', 'मारपीट')
        .replaceAll('छेडछाड', 'छेड़छाड़')
        .replaceAll('लुटपाट', 'लूटपाट')
        .replaceAll('चार्जसीट', 'चार्जशीट')
        .replaceAll('चार्ज़शीट', 'चार्जशीट')
        .replaceAll('रीमांड', 'रिमांड')
        .replaceAll('साक्षय', 'साक्ष्य')
        .replaceAll('आतमहत्या', 'आत्महत्या')
        .replaceAll('तलासी', 'तलाशी')
        .replaceAll('जप्ती', 'जब्ती')
        .replaceAll('मानहानी', 'मानहानि')
        .replaceAll('षडयंत्र', 'षड्यंत्र')
        .replaceAll('शड़यंत्र', 'षड्यंत्र')
        .replaceAll('चाकु', 'चाकू')
        .replaceAll('धमकि', 'धमकी')
        .replaceAll('संपती', 'संपत्ति')
        .replaceAll('ब्यान', 'बयान')
        .replaceAll('गम्भीर', 'गंभीर')
        .replaceAll('वारण्ट', 'वारंट')
        .replaceAll('छिना', 'छीना')
        .replaceAll('इलेक्ट्रानिक', 'इलेक्ट्रॉनिक');
  }

  static const Map<String, List<String>> _hinglishMap = {
    'chaku': ['knife', 'weapon', 'hurt'],
    'chaaku': ['knife', 'weapon', 'hurt'],
    'hatya': ['murder', 'homicide', 'death'],
    'murder': ['murder', 'homicide'],
    'katl': ['murder', 'homicide'],
    'qatl': ['murder', 'homicide'],
    'katal': ['murder', 'homicide'],
    'chori': ['theft', 'stolen'],
    'chheen': ['snatching', 'theft'],
    'chheena': ['snatching', 'theft'],
    'loot': ['robbery', 'dacoity'],
    'lootpaat': ['robbery', 'dacoity'],
    'dakaiti': ['dacoity', 'robbery'],
    'dhokha': ['cheating', 'fraud'],
    'dhokhadhadi': ['cheating', 'fraud', 'forgery'],
    'thagi': ['cheating', 'fraud'],
    'farzi': ['forgery', 'cheating', 'fraud'],
    'nakli': ['forgery', 'counterfeit'],
    'dhamki': ['intimidation', 'threat'],
    'marpeet': ['assault', 'hurt', 'force'],
    'marpit': ['assault', 'hurt', 'force'],
    'hamla': ['assault', 'attack', 'hurt'],
    'chedchad': ['molestation', 'modesty', 'harassment'],
    'apaharan': ['kidnapping', 'abduction'],
    'firoti': ['ransom', 'kidnapping', 'extortion'],
    'wasooli': ['extortion'],
    'balatkar': ['rape', 'sexual'],
    'zamanat': ['bail', 'anticipatory'],
    'giraftari': ['arrest', 'custody'],
    'arrest': ['arrest', 'custody', 'warrant'],
    'remand': ['remand', 'custody'],
    'chargesheet': ['chargesheet', 'report', 'investigation'],
    'fir': ['information', 'cognizable', 'report'],
    'saboot': ['evidence', 'proof'],
    'gawah': ['witness', 'evidence'],
    'talashi': ['search', 'seizure'],
    'zabti': ['seizure', 'search'],
    'dahej': ['dowry', 'cruelty'],
    'tejab': ['acid'],
    'acid': ['acid'],
    'cctv': ['electronic', 'record', 'computer'],
    'otp': ['cheating', 'fraud', 'electronic'],
    'upi': ['cheating', 'fraud', 'electronic'],
    'maanhani': ['defamation'],
    'danga': ['rioting', 'affray', 'assembly'],
    'हत्या': ['murder', 'homicide'],
    'मर्डर': ['murder', 'homicide'],
    'कत्ल': ['murder', 'homicide'],
    'चोरी': ['theft', 'stolen'],
    'चुराया': ['theft', 'stolen'],
    'चुरा': ['theft', 'stolen'],
    'छीन': ['snatching', 'robbery'],
    'झपटी': ['snatching'],
    'झपटमारी': ['snatching'],
    'लूट': ['robbery', 'dacoity'],
    'लूटपाट': ['robbery', 'dacoity'],
    'डकैती': ['dacoity', 'robbery'],
    'चाकू': ['knife', 'weapon', 'hurt'],
    'गोली': ['hurt', 'attempt', 'murder'],
    'तेजाब': ['acid', 'hurt'],
    'एसिड': ['acid', 'hurt'],
    'धोखाधड़ी': ['cheating', 'fraud'],
    'ठगी': ['cheating', 'fraud'],
    'धोखा': ['cheating', 'fraud'],
    'ओटीपी': ['cheating', 'fraud', 'electronic'],
    'यूपीआई': ['cheating', 'fraud', 'electronic'],
    'फर्जी': ['forgery', 'cheating'],
    'जाली': ['forgery', 'counterfeit'],
    'कूटरचना': ['forgery'],
    'धमकी': ['intimidation', 'threat'],
    'अभित्रास': ['intimidation', 'threat'],
    'मारपीट': ['assault', 'hurt'],
    'उपहति': ['hurt'],
    'पीटा': ['hurt', 'assault'],
    'चोट': ['hurt', 'grievous'],
    'अपहरण': ['kidnapping', 'abduction'],
    'फिरौती': ['ransom', 'kidnapping'],
    'बंधक': ['confinement', 'kidnapping'],
    'रास्ता': ['restraint', 'wrongful'],
    'बलात्कार': ['rape', 'sexual'],
    'छेड़छाड़': ['molestation', 'modesty'],
    'लज्जा': ['modesty', 'woman'],
    'दहेज': ['dowry', 'cruelty'],
    'जमानत': ['bail', 'bond'],
    'गिरफ्तारी': ['arrest', 'custody'],
    'गिरफ्तार': ['arrest', 'custody'],
    'रिमांड': ['remand', 'custody'],
    'तलाशी': ['search'],
    'जब्त': ['seizure', 'property'],
    'जब्ती': ['seizure', 'property'],
    'चार्जशीट': ['police', 'report'],
    'एफआईआर': ['information', 'cognizable'],
    'साक्ष्य': ['evidence', 'proof'],
    'सबूत': ['evidence', 'proof'],
    'गवाह': ['witness', 'examination'],
    'बयान': ['statement', 'examination'],
    'सीसीटीवी': ['electronic', 'record'],
    'इलेक्ट्रॉनिक': ['electronic', 'record'],
    'मानहानि': ['defamation', 'reputation'],
    'रिष्टि': ['mischief', 'damage'],
    'तोड़फोड़': ['mischief', 'damage'],
    'आगजनी': ['arson', 'fire'],
    'अतिचार': ['trespass', 'house'],
    'षड्यंत्र': ['conspiracy'],
    'दुष्प्रेरण': ['abetment'],
    'आत्महत्या': ['suicide', 'abetment'],
    'बलवा': ['rioting', 'unlawful'],
    'दंगा': ['affray', 'rioting'],
    'वसूली': ['extortion'],
    'नकली': ['forged', 'fake', 'forgery'],
    'नोट': ['counterfeit', 'currency'],
    'सिक्के': ['counterfeit', 'coin'],
    'मुद्रा': ['counterfeit', 'currency'],
    'हस्ताक्षर': ['forgery', 'document'],
    'किरायानामा': ['forgery', 'document'],
    'नाबालिग': ['minor', 'child'],
    'लाश': ['murder', 'evidence'],
    'शव': ['murder', 'evidence'],
    'फसल': ['mischief', 'fire', 'crop'],
    'जानवर': ['animal', 'mischief'],
    'पशु': ['animal', 'mischief'],
    'कबाड़ी': ['stolen', 'property'],
    'धरोहर': ['trust', 'breach', 'misappropriation'],
    'हड़प': ['breach', 'trust', 'misappropriation'],
    'अफवाह': ['rumour', 'public', 'mischief'],
    'हफ्ता': ['extortion'],
    'रंगदारी': ['extortion'],
    'चिकित्सीय': ['medical', 'examination'],
    'मेडिकल': ['medical', 'examination'],
    'वकील': ['advocate', 'arrest'],
    'द्विविवाह': ['bigamy', 'marriage'],
    'परित्याग': ['abandonment', 'child'],
    'गर्भपात': ['miscarriage'],
    'तस्करी': ['trafficking'],
    'फरार': ['abscond', 'proclamation'],
    'peet': ['hurt', 'assault'],
    'pit': ['hurt', 'assault'],
    'गला': ['murder', 'attempt'],
    'दबोच': ['confinement', 'restraint'],
    'गुप्त': ['voyeurism', 'privacy'],
    'विवाह': ['bigamy', 'marriage'],
    'हड्डी': ['grievous', 'hurt'],
    'धूमिल': ['defamation', 'reputation'],
  };

  static const Map<String, List<String>> _synonymMap = {
    'knife': ['knife', 'weapon', 'arms', 'hurt', 'grievous'],
    'acid': ['acid', 'chemical', 'grievous', 'hurt'],
    'murder': ['murder', 'culpable', 'homicide', 'death'],
    'theft': ['theft', 'steal', 'stolen', 'snatching', 'property'],
    'snatching': ['snatching', 'theft', 'robbery'],
    'fraud': ['fraud', 'cheating', 'dishonest', 'forgery', 'misappropriation'],
    'assault': ['assault', 'hurt', 'force', 'attack'],
    'cybercrime': ['cyber', 'electronic', 'computer', 'digital', 'cheating'],
    'cyber': ['cyber', 'electronic', 'computer', 'digital'],
    'kidnapping': ['kidnapping', 'abduction', 'confinement'],
    'threat': ['threat', 'intimidation', 'extortion'],
    'trespass': ['trespass', 'house', 'property', 'unlawful'],
    'damage': ['damage', 'mischief', 'destruction', 'property'],
    'mobile': ['mobile', 'electronic', 'theft', 'snatching'],
    'bail': ['bail', 'anticipatory', 'bond', 'surety'],
    'arrest': ['arrest', 'custody', 'warrant', 'detention'],
  };

  static const Set<String> _stopWords = {
    'a', 'an', 'the', 'is', 'are', 'was', 'were', 'in', 'on', 'at', 'to',
    'of', 'for', 'and', 'or', 'my', 'me', 'i', 'he', 'she', 'they', 'person',
    'someone', 'with', 'without', 'by', 'from', 'that', 'this', 'it',
    'se', 'ke', 'ka', 'ki', 'ko', 'ne', 'mein', 'par', 'hai', 'hain',
    'ho', 'gaya', 'gayi', 'gaye', 'kar', 'di', 'liya', 'diya', 'tha', 'thi',
    'का', 'की', 'के', 'को', 'ने', 'से', 'में', 'पर', 'है', 'हैं', 'था', 'थी', 'थे',
    'हो', 'गया', 'गई', 'गए', 'हुआ', 'हुई', 'हुए', 'रहा', 'रही', 'रहे', 'किया', 'कर',
    'करके', 'दिया', 'लिया', 'लिए', 'दी', 'ली', 'यह', 'वह', 'इस', 'उस', 'अपने',
    'मेरा', 'मेरी', 'मेरे', 'उसने', 'एक', 'तो', 'भी', 'ही', 'और', 'या', 'क्या',
    'कैसे', 'कहाँ', 'कहां', 'कब', 'कौन', 'वाला', 'वाले', 'वाली', 'बताइए', 'बताओ',
    'चाहिए', 'होता', 'होती', 'होते', 'अनुसार', 'द्वारा', 'गयी',
  };

  /// Normalizes raw text into clean lowercase tokens.
  static List<String> tokenize(String raw) {
    final cleaned = normalizeDevanagari(raw)
        .replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}\s]+', unicode: true), ' ')
        .trim();
    if (cleaned.isEmpty) return const [];
    return cleaned
        .split(RegExp(r'\s+'))
        .where((t) => t.length >= 2 && !_stopWords.contains(t))
        .toList();
  }

  /// Expands tokens with Hinglish/Hindi mappings and verified legal synonyms.
  static List<String> expandTokens(String raw) {
    final base = tokenize(raw);
    final out = <String>{};
    for (final t in base) {
      out.add(t);
      final h = _hinglishMap[t];
      if (h != null) out.addAll(h);
      final s = _synonymMap[t];
      if (s != null) out.addAll(s);
    }
    return out.take(24).toList();
  }

  /// Builds a safe SQLite FTS5 MATCH expression using prefix matching.
  static String buildSafeFts5Query(List<String> terms) {
    final safe = <String>[];
    for (final t in terms) {
      final clean = t.replaceAll(RegExp(r'[^\p{L}\p{M}\p{N}]', unicode: true), '');
      if (clean.length < 2) continue;
      final upper = clean.toUpperCase();
      if (upper == 'AND' || upper == 'OR' || upper == 'NOT' || upper == 'NEAR') {
        continue;
      }
      safe.add('"$clean"*');
    }
    return safe.join(' OR ');
  }
}

