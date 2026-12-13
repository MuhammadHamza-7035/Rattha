/// Leetspeak-aware profanity detection over a bundled word list.
///
/// Pure Dart: the word list is loaded from an asset by the data layer.
class ProfanityFilter {
  ProfanityFilter(Iterable<String> words)
    : _words = {for (final word in words) _leet(word.trim().toLowerCase())}
        ..removeWhere((word) => word.length < 2);

  /// Parses one-word-per-line text. Lines starting with `#` are comments.
  factory ProfanityFilter.fromText(String text) {
    return ProfanityFilter(
      text
          .split(RegExp(r'[\r\n]+'))
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty && !line.startsWith('#')),
    );
  }

  final Set<String> _words;

  bool get isEmpty => _words.isEmpty;

  /// True when [value] contains a blocked word, including `f_u_c_k`,
  /// `sh1t`, and `a55` style obfuscation.
  bool isProfane(String value) {
    if (_words.isEmpty || value.isEmpty) return false;

    final normalized = _leet(value.toLowerCase());
    final tokens = normalized
        .split(RegExp(r'[^a-z0-9]+'))
        .where((token) => token.isNotEmpty);

    for (final token in tokens) {
      if (_words.contains(token)) return true;
      // Long words are flagged inside longer tokens ("fuckface").
      for (final word in _words) {
        if (word.length >= 4 && token.contains(word)) return true;
      }
    }

    // Catch words broken by separators: "f u c k" / "f_u_c_k".
    final compact = normalized.replaceAll(RegExp(r'[^a-z0-9]'), '');
    for (final word in _words) {
      if (word.length >= 4 && compact.contains(word)) return true;
    }
    return false;
  }

  static String _leet(String value) {
    const map = {
      '0': 'o',
      '1': 'i',
      '3': 'e',
      '4': 'a',
      '5': 's',
      '7': 't',
      '8': 'b',
      '9': 'g',
      '@': 'a',
      r'$': 's',
      '!': 'i',
      '|': 'i',
      '+': 't',
    };
    final buffer = StringBuffer();
    for (final char in value.split('')) {
      buffer.write(map[char] ?? char);
    }
    return buffer.toString();
  }

  /// Lowercases and flags leetspeak, used by [isProfane] on raw input.
  static String normalizeForProfanity(String value) =>
      _leet(value.trim().toLowerCase());
}
