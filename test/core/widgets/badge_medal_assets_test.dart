import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/core/widgets/badge_medal.dart';

void main() {
  test('every badge family has a medal SVG under 3 KB', () {
    const families = <String>{
      'streak',
      'cardsReviewed',
      'cardsMastered',
      'goalsHit',
      'nightOwl',
      'earlyBird',
      'decksStudied',
      'timeInvested',
      'perfectSessions',
      'marathon',
      'retention',
    };

    expect(badgeFamilyAssets.keys.toSet(), families);
    for (final entry in badgeFamilyAssets.entries) {
      final file = File(entry.value);
      expect(file.existsSync(), isTrue, reason: '${entry.value} is missing');
      expect(
        file.lengthSync(),
        lessThan(3072),
        reason: '${entry.value} must stay under 3 KB',
      );
    }
  });

  test('the flip-card illustration used by the empty states exists', () {
    final illustration = File('assets/svg/flip_spark.svg');

    expect(illustration.existsSync(), isTrue);
    expect(illustration.lengthSync(), lessThan(3072));
  });
}
