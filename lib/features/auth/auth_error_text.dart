import 'package:rattha/features/auth/domain/auth_failure.dart';
import 'package:rattha/features/auth/domain/auth_validators.dart';
import 'package:rattha/l10n/app_localizations.dart';

/// Localized copy for every [AuthFailureCode].
String authFailureText(AppLocalizations l10n, AuthFailure failure) {
  return switch (failure.code) {
    AuthFailureCode.invalidEmail => l10n.authErrorInvalidEmail,
    AuthFailureCode.weakPassword => l10n.authErrorWeakPassword,
    AuthFailureCode.emailAlreadyInUse => l10n.authErrorEmailInUse,
    AuthFailureCode.wrongCredentials => l10n.authErrorWrongCredentials,
    AuthFailureCode.userDisabled => l10n.authErrorUserDisabled,
    AuthFailureCode.tooManyRequests => l10n.authErrorTooMany,
    AuthFailureCode.network => l10n.authErrorNetwork,
    AuthFailureCode.requiresRecentLogin => l10n.authErrorRecentLogin,
    AuthFailureCode.usernameTaken => l10n.authErrorUsernameTaken,
    AuthFailureCode.permissionDenied => l10n.authErrorPermissionDenied,
    AuthFailureCode.invalidUsername => l10n.authErrorInvalidUsername,
    AuthFailureCode.profanity => l10n.authErrorProfanity,
    AuthFailureCode.cancelled => '',
    AuthFailureCode.unavailable => l10n.authErrorUnavailable,
    AuthFailureCode.unknown => l10n.authErrorUnknown,
  };
}

String emailErrorText(AppLocalizations l10n, EmailError error) {
  return switch (error) {
    EmailError.empty => l10n.authEmailEmpty,
    EmailError.invalid => l10n.authEmailInvalid,
  };
}

String passwordErrorText(AppLocalizations l10n, PasswordError error) {
  return switch (error) {
    PasswordError.empty => l10n.authPasswordEmpty,
    PasswordError.tooShort => l10n.authPasswordTooShort,
  };
}

String usernameErrorText(AppLocalizations l10n, UsernameError error) {
  return switch (error) {
    UsernameError.empty => l10n.createProfileUsernameEmpty,
    UsernameError.length => l10n.createProfileUsernameLength,
    UsernameError.characters => l10n.createProfileUsernameCharacters,
    UsernameError.profane => l10n.createProfileUsernameProfane,
  };
}
