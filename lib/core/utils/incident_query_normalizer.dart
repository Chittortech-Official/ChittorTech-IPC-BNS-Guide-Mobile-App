/// Deterministic query normalizer, Hinglish/Hindi mapper, verified synonym
/// expander, and safe SQLite FTS5 query builder for Incident Search (Phase I).
class IncidentQueryNormalizer {
  IncidentQueryNormalizer._();

  static const Map<String, List<String>> _hinglishMap = {
    'chaku': ['knife', 'weapon', 'arms', 'hurt'],
    'chaaku': ['knife', 'weapon', 'arms', 'hurt'],
    'hatya': ['murder', 'homicide', 'death'],
    'katl': ['murder', 'homicide'],
    'qatl': ['murder', 'homicide'],
    'chori': ['theft', 'stolen', 'snatching'],
    'loot': ['robbery', 'dacoity', 'theft'],
    'dakaiti': ['dacoity', 'robbery'],
    'dhokha': ['cheating', 'fraud', 'dishonest'],
    'dhokhadhadi': ['cheating', 'fraud', 'forgery'],
    'farzi': ['forgery', 'cheating', 'fraud'],
    'dhamki': ['intimidation', 'threat'],
    'marpeet': ['assault', 'hurt', 'force'],
    'hamla': ['assault', 'attack', 'hurt'],
    'apaharan': ['kidnapping', 'abduction'],
    'balatkar': ['rape', 'sexual'],
    'zamanat': ['bail', 'anticipatory'],
    'giraftari': ['arrest', 'custody'],
    'fir': ['information', 'cognizable', 'report'],
    'saboot': ['evidence', 'proof'],
    'gawah': ['witness', 'evidence'],
    'हत्या': ['murder', 'homicide'],
    'चोरी': ['theft', 'stolen'],
    'चाकू': ['knife', 'weapon', 'hurt'],
    'धोखाधड़ी': ['cheating', 'fraud'],
    'धमकी': ['intimidation', 'threat'],
    'मारपीट': ['assault', 'hurt'],
    'अपहरण': ['kidnapping', 'abduction'],
    'ज़मानत': ['bail'],
    'जमानत': ['bail'],
    'गिरफ्तारी': ['arrest'],
    'साक्ष्य': ['evidence', 'proof'],
  };

  static const Map<String, List<String>> _synonymMap = {
    'knife': ['knife', 'weapon', 'arms', 'hurt', 'grievous'],
    'murder': ['murder', 'culpable', 'homicide', 'death'],
    'theft': ['theft', 'steal', 'stolen', 'snatching', 'property'],
    'fraud': ['fraud', 'cheating', 'dishonest', 'forgery', 'misappropriation'],
    'assault': ['assault', 'hurt', 'force', 'battery', 'attack'],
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
    'someone', 'with', 'without', 'by', 'from', 'that', 'this', 'it', 'se',
    'ke', 'ka', 'ki', 'ko', 'ne', 'mein', 'par',
  };

  /// Normalizes raw text into clean lowercase tokens.
  static List<String> tokenize(String raw) {
    final cleaned = raw
        .toLowerCase()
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
    return out.take(16).toList();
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

