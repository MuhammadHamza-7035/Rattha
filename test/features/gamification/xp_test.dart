import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/gamification/domain/xp.dart';

void main() {
  test('answer XP follows the product table', () {
    expect(xpForAnswer(XpRating.again, firstViewOfNewCard: false), 3);
    expect(xpForAnswer(XpRating.hard, firstViewOfNewCard: false), 7);
    expect(xpForAnswer(XpRating.good, firstViewOfNewCard: false), 12);
    expect(xpForAnswer(XpRating.easy, firstViewOfNewCard: false), 15);
  });

  test('first view of a new card adds five XP', () {
    expect(xpForAnswer(XpRating.again, firstViewOfNewCard: true), 8);
    expect(xpForAnswer(XpRating.good, firstViewOfNewCard: true), 17);
    expect(xpForAnswer(XpRating.easy, firstViewOfNewCard: true), 20);
  });

  test('level step costs follow the two-part formula', () {
    expect(levelStepCost(1), 100);
    expect(levelStepCost(10), 1000);
    expect(levelStepCost(11), 1300);
    expect(levelStepCost(12), 1600);
  });

  test('level 10 to 11 and 12 to 13 boundaries are exact', () {
    // 100 + 200 + ... + 900 = 4500 XP reaches level 10.
    expect(levelFromXp(4499), 9);
    expect(levelFromXp(4500), 10);
    // Level 10 costs 1000, so level 11 starts at 5500.
    expect(levelFromXp(5499), 10);
    expect(levelFromXp(5500), 11);
    // Level 11 costs 1300, so level 12 starts at 6800.
    expect(levelFromXp(6799), 11);
    expect(levelFromXp(6800), 12);
    // Level 12 costs 1600, so level 13 starts at 8400.
    expect(levelFromXp(8399), 12);
    expect(levelFromXp(8400), 13);
  });

  test('xp progress reports XP inside the current level', () {
    final progress = xpProgressFor(6800 + 160);
    expect(progress.level, 12);
    expect(progress.xpInLevel, 160);
    expect(progress.xpForNextLevel, 1600);
    expect(progress.fraction, closeTo(0.1, 0.0001));
    expect(xpToNextLevel(12), 1600);
  });

  test('negative XP never drops below level one', () {
    expect(levelFromXp(-50), 1);
    expect(xpProgressFor(-50).xpInLevel, 0);
  });
}
