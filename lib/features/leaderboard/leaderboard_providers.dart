import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/features/leaderboard/data/leaderboard_data_source.dart';
import 'package:rattha/features/leaderboard/data/leaderboard_repository_impl.dart';
import 'package:rattha/features/leaderboard/domain/leaderboard_repository.dart';

/// Feature composition root. Presentation only sees the domain contract.
final leaderboardRepositoryProvider = Provider<LeaderboardRepository>((ref) {
  return LeaderboardRepositoryImpl(FirestoreLeaderboardDataSource());
});
