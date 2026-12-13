import 'package:flutter/services.dart';
import 'package:rattha/features/auth/domain/profanity_filter.dart';

/// Loads the bundled profanity list once and caches it.
class ProfanityWordList {
  const ProfanityWordList._();

  static const assetPath = 'assets/data/profanity_words.txt';

  static ProfanityFilter? _cached;
  static Future<ProfanityFilter>? _loading;

  static Future<ProfanityFilter> load() {
    final cached = _cached;
    if (cached != null) return Future.value(cached);
    return _loading ??= _readAsset();
  }

  static Future<ProfanityFilter> _readAsset() async {
    try {
      final text = await rootBundle.loadString(assetPath);
      final filter = ProfanityFilter.fromText(text);
      _cached = filter;
      return filter;
    } catch (_) {
      // Missing asset must never block sign-up; validation fails open.
      final fallback = ProfanityFilter(<String>[]);
      _cached = fallback;
      return fallback;
    } finally {
      _loading = null;
    }
  }
}
