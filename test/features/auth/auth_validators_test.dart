import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/auth/domain/auth_validators.dart';
import 'package:rattha/features/auth/domain/profanity_filter.dart';

void main() {
  final cleanFilter = ProfanityFilter(const []);

  group('email', () {
    test('accepts normal addresses', () {
      expect(validateEmail('moeen@email.com'), isNull);
      expect(validateEmail('  moeen.dev+study@uni.edu  '), isNull);
    });

    test('rejects empty and malformed addresses', () {
      expect(validateEmail(''), EmailError.empty);
      expect(validateEmail('   '), EmailError.empty);
      expect(validateEmail('moeen'), EmailError.invalid);
      expect(validateEmail('moeen@email'), EmailError.invalid);
      expect(validateEmail('moeen @email.com'), EmailError.invalid);
      expect(validateEmail('@email.com'), EmailError.invalid);
    });
  });

  group('password', () {
    test('requires at least 8 characters', () {
      expect(validatePassword(''), PasswordError.empty);
      expect(validatePassword('1234567'), PasswordError.tooShort);
      expect(validatePassword('12345678'), isNull);
    });

    test('confirmation must match exactly', () {
      expect(passwordsMatch('password1', 'password1'), isTrue);
      expect(passwordsMatch('password1', 'password2'), isFalse);
      expect(passwordsMatch('password1', 'password1 '), isFalse);
    });
  });

  group('username', () {
    test('normalizes with trim and lowercase', () {
      expect(normalizeUsername('  Moeen_Dev '), 'moeen_dev');
    });

    test('accepts 3-16 lowercase letters, digits and underscore', () {
      expect(validateUsername('abc', filter: cleanFilter), isNull);
      expect(validateUsername('moeen_dev', filter: cleanFilter), isNull);
      expect(validateUsername('a_1_b', filter: cleanFilter), isNull);
      expect(validateUsername('abcdefghijklmnop', filter: cleanFilter), isNull);
      expect(validateUsername('MOEEN_DEV', filter: cleanFilter), isNull);
    });

    test('rejects empty, short, long and invalid characters', () {
      expect(validateUsername('', filter: cleanFilter), UsernameError.empty);
      expect(validateUsername('ab', filter: cleanFilter), UsernameError.length);
      expect(
        validateUsername('abcdefghijklmnopq', filter: cleanFilter),
        UsernameError.length,
      );
      expect(
        validateUsername('moeen-dev', filter: cleanFilter),
        UsernameError.characters,
      );
      expect(
        validateUsername('moeen dev', filter: cleanFilter),
        UsernameError.characters,
      );
      expect(
        validateUsername('moeen.dev', filter: cleanFilter),
        UsernameError.characters,
      );
    });

    test('rejects words from the profanity filter', () {
      final filter = ProfanityFilter(['fuck', 'shit']);
      expect(
        validateUsername('f_u_c_k', filter: filter),
        UsernameError.profane,
      );
      expect(validateUsername('sh1t', filter: filter), UsernameError.profane);
      expect(validateUsername('study_hard', filter: filter), isNull);
    });
  });
}
