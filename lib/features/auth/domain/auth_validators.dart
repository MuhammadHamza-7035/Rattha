import 'package:rattha/features/auth/domain/profanity_filter.dart';

/// Field-level validation errors. The UI maps them to localized copy.
enum EmailError { empty, invalid }

enum PasswordError { empty, tooShort }

enum UsernameError { empty, length, characters, profane }

const minPasswordLength = 8;
const minUsernameLength = 3;
const maxUsernameLength = 16;

final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]{2,}$');
final _usernamePattern = RegExp(r'^[a-z0-9_]+$');

/// Trims and lowercases a typed username.
String normalizeUsername(String value) => value.trim().toLowerCase();

EmailError? validateEmail(String value) {
  final email = value.trim();
  if (email.isEmpty) return EmailError.empty;
  if (!_emailPattern.hasMatch(email)) return EmailError.invalid;
  return null;
}

PasswordError? validatePassword(String value) {
  if (value.isEmpty) return PasswordError.empty;
  if (value.length < minPasswordLength) return PasswordError.tooShort;
  return null;
}

bool passwordsMatch(String password, String confirmation) =>
    password == confirmation;

/// Validates the normalized username against the format rules and [filter].
UsernameError? validateUsername(
  String value, {
  required ProfanityFilter filter,
}) {
  final username = normalizeUsername(value);
  if (username.isEmpty) return UsernameError.empty;
  if (username.length < minUsernameLength ||
      username.length > maxUsernameLength) {
    return UsernameError.length;
  }
  if (!_usernamePattern.hasMatch(username)) return UsernameError.characters;
  if (filter.isProfane(username)) return UsernameError.profane;
  return null;
}
