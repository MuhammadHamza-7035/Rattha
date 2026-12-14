/// Friend codes are short shareable identifiers stored at
/// `friend_codes/{code}` with the owner uid as the only field.
///
/// The alphabet omits `0`/`O` and `1`/`I` so a code can be read aloud or
/// typed from a screenshot without ambiguity.
const friendCodeAlphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// Length of a friend code, without any display separator.
const friendCodeLength = 8;

/// Uppercases [value] and drops spaces, dashes and everything else typed.
String normalizeFriendCode(String value) {
  return value.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');
}

/// True when [value] normalizes to exactly 8 unambiguous characters.
bool isValidFriendCode(String value) {
  final code = normalizeFriendCode(value);
  if (code.length != friendCodeLength) return false;
  for (final character in code.split('')) {
    if (!friendCodeAlphabet.contains(character)) return false;
  }
  return true;
}

/// Groups a code as `ABCD-EFGH` for display. Copy/share still normalize, so
/// either form can be pasted back into the Add field.
String formatFriendCode(String value) {
  final code = normalizeFriendCode(value);
  if (code.length != friendCodeLength) return code;
  return '${code.substring(0, 4)}-${code.substring(4)}';
}
