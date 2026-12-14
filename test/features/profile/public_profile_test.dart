import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/profile/domain/public_profile.dart';

void main() {
  final now = DateTime(2026, 12, 14, 12);

  group('username change window', () {
    test('first change is always allowed', () {
      final window = usernameChangeWindow(now: now);
      expect(window.canChange, isTrue);
      expect(window.daysRemaining, 0);
    });

    test('blocked inside the 30-day cooldown', () {
      final window = usernameChangeWindow(
        lastChangedAt: now.subtract(const Duration(days: 18)),
        now: now,
      );
      expect(window.canChange, isFalse);
      expect(window.daysRemaining, 12);
    });

    test('allowed again after 30 days', () {
      final window = usernameChangeWindow(
        lastChangedAt: now.subtract(const Duration(days: 30)),
        now: now,
      );
      expect(window.canChange, isTrue);
    });

    test('rounds up partial days so the UI never says 0 days left', () {
      final window = usernameChangeWindow(
        lastChangedAt: now.subtract(const Duration(days: 29, hours: 23)),
        now: now,
      );
      expect(window.canChange, isFalse);
      expect(window.daysRemaining, 1);
    });
  });
}
