import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rattha/features/auth/auth_providers.dart';
import 'package:rattha/features/friends/data/friends_data_source.dart';
import 'package:rattha/features/friends/data/friends_repository_impl.dart';
import 'package:rattha/features/friends/domain/friend_models.dart';
import 'package:rattha/features/friends/domain/friends_repository.dart';

/// Feature composition root. Presentation only sees the domain contract.
final friendsRepositoryProvider = Provider<FriendsRepository>((ref) {
  return FriendsRepositoryImpl(FirestoreFriendsDataSource());
});

/// The signed-in user's shareable code.
final friendCodeProvider = FutureProvider<String>((ref) {
  return ref.watch(friendsRepositoryProvider).myFriendCode();
});

final friendsListProvider = StreamProvider<List<FriendSummary>>((ref) {
  return ref.watch(friendsRepositoryProvider).watchFriends();
});

final incomingRequestsProvider = StreamProvider<List<FriendRequestSummary>>((
  ref,
) {
  return ref.watch(friendsRepositoryProvider).watchIncomingRequests();
});

final blockedUsersProvider = StreamProvider<List<BlockedUserSummary>>((ref) {
  return ref.watch(friendsRepositoryProvider).watchBlockedUsers();
});

/// Public profile + relationship for screen 28.
class OtherProfileView {
  const OtherProfileView({required this.profile, required this.status});

  final PublicUserProfile? profile;
  final FriendLinkStatus status;

  bool get hidden => status == FriendLinkStatus.blocked;
}

final otherProfileProvider = FutureProvider.family<OtherProfileView, String>((
  ref,
  uid,
) async {
  final me = ref.watch(currentAuthAccountProvider)?.uid;
  if (me == null) {
    throw const FriendsException(FriendsFailure.unauthenticated);
  }
  final repository = ref.watch(friendsRepositoryProvider);
  final status = await repository.linkStatus(uid);
  if (status == FriendLinkStatus.blocked) {
    return OtherProfileView(profile: null, status: status);
  }
  final profile = await repository.fetchPublicProfile(uid);
  return OtherProfileView(profile: profile, status: status);
});
