import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/profile/domain/profile_stats.dart';

void main() {
  final now = DateTime(2026, 12, 16, 12);

  ProfileReviewEntry review({
    required String cardId,
    required String tagsText,
    required int rating,
    DateTime? at,
  }) {
    return ProfileReviewEntry(
      reviewedAt: at ?? DateTime(2026, 12, 15, 9),
      rating: rating,
      previousState: 'review',
      cardId: cardId,
      tagsText: tagsText,
    );
  }

  test('ranks tags by lowest retention and returns reviews/cards', () {
    final entries = <ProfileReviewEntry>[];
    for (var index = 0; index < 2; index++) {
      entries.add(
        review(cardId: 'card-a$index', tagsText: '["trees"]', rating: 1),
      );
    }
    for (var index = 0; index < 2; index++) {
      entries.add(
        review(
          cardId: 'card-b$index',
          tagsText: '["arrays"]',
          rating: index == 0 ? 1 : 2,
        ),
      );
    }
    for (var index = 0; index < 2; index++) {
      entries.add(
        review(cardId: 'card-c$index', tagsText: '["graphs"]', rating: 3),
      );
    }

    final result = const GetWeakTags(minReviews: 2)(entries, now: now);

    expect(result.map((tag) => tag.tag), ['trees', 'arrays', 'graphs']);
    expect(result[0].retentionPercent, 0);
    expect(result[0].reviews, 2);
    expect(result[0].cards, 2);
    expect(result[1].retention, closeTo(0.5, 0.0001));
    expect(result[2].retentionPercent, 100);
  });

  test('minReviews defaults to 20 and filters weaker tags', () {
    final entries = <ProfileReviewEntry>[
      for (var index = 0; index < 19; index++)
        review(cardId: 'weak-$index', tagsText: '["weak"]', rating: 1),
      for (var index = 0; index < 20; index++)
        review(cardId: 'strong-$index', tagsText: '["strong"]', rating: 2),
    ];

    final result = const GetWeakTags()(entries, now: now);

    expect(result, hasLength(1));
    expect(result.single.tag, 'strong');
    expect(result.single.reviews, 20);
    expect(result.single.cards, 20);
  });

  test('normalizes tag case, whitespace and separators', () {
    final entries = <ProfileReviewEntry>[
      for (var index = 0; index < 10; index++)
        review(cardId: 'upper-$index', tagsText: '["Graphs"]', rating: 1),
      for (var index = 0; index < 10; index++)
        review(
          cardId: 'spaced-$index',
          tagsText: '["  graphs  ", " Sorting "]',
          rating: 2,
        ),
    ];

    final result = const GetWeakTags()(entries, now: now);

    expect(result.map((tag) => tag.tag), ['graphs']);
    expect(result.single.reviews, 20);
    expect(result.single.cards, 20);
    expect(parseNoteTags('["Graphs", "  graphs ", ""]'), ['graphs']);
  });

  test('ignores answers outside the 30-day window and non-review states', () {
    final entries = <ProfileReviewEntry>[
      for (var index = 0; index < 20; index++)
        review(cardId: 'recent-$index', tagsText: '["graphs"]', rating: 2),
      review(
        cardId: 'old',
        tagsText: '["old"]',
        rating: 2,
        at: DateTime(2026, 11, 1, 9),
      ),
      ProfileReviewEntry(
        reviewedAt: DateTime(2026, 12, 15, 9),
        rating: 2,
        previousState: 'learning',
        cardId: 'learning',
        tagsText: '["learning"]',
      ),
    ];

    final result = const GetWeakTags()(entries, now: now);

    expect(result.map((tag) => tag.tag), ['graphs']);
  });
}
