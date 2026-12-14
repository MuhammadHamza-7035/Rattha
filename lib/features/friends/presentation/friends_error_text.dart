import 'package:rattha/features/friends/domain/friend_models.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Maps a typed friends failure to localized copy.
String friendsFailureText(AppLocalizations l10n, FriendsFailure failure) {
  return switch (failure) {
    FriendsFailure.unauthenticated => l10n.friendsGuestTitle,
    FriendsFailure.offline => l10n.friendsErrorNetwork,
    FriendsFailure.invalidCode => l10n.friendsErrorInvalidCode,
    FriendsFailure.notFound => l10n.friendsErrorNotFound,
    FriendsFailure.alreadyFriends => l10n.friendsErrorAlreadyFriends,
    FriendsFailure.yourself => l10n.friendsErrorYourself,
    FriendsFailure.blocked => l10n.friendsErrorBlocked,
    FriendsFailure.requestPending => l10n.friendsErrorGeneric,
    FriendsFailure.noRequest => l10n.friendsErrorNoRequest,
    FriendsFailure.invalidNote => l10n.reportNoteTooLong,
    FriendsFailure.unknown => l10n.friendsErrorGeneric,
  };
}
