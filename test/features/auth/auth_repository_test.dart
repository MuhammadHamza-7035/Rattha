import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:rattha/features/auth/data/auth_gateway.dart';
import 'package:rattha/features/auth/data/firebase_auth_repository.dart';
import 'package:rattha/features/auth/data/unavailable_auth_repository.dart';
import 'package:rattha/features/auth/domain/auth_account.dart';
import 'package:rattha/features/auth/domain/auth_failure.dart';
import 'package:rattha/features/auth/domain/user_profile.dart';

class _MockAuthGateway extends Mock implements AuthGateway {}

class _MockProfileGateway extends Mock implements ProfileGateway {}

const _passwordAccount = AuthAccount(
  uid: 'uid-1',
  email: 'moeen@email.com',
  isPasswordAccount: true,
);

const _googleAccount = AuthAccount(uid: 'uid-1', email: 'moeen@email.com');

UserProfile _profile({String username = 'moeen_dev'}) {
  return UserProfile(
    uid: 'uid-1',
    username: username,
    avatarId: 'owl',
    level: 3,
    totalXp: 120,
    currentStreak: 2,
    bestStreak: 4,
    cardsReviewed: 10,
    joinedAt: DateTime(2026, 1, 1),
    friendCode: 'ABCD2345',
  );
}

Matcher _failure(AuthFailureCode code) =>
    isA<AuthFailure>().having((failure) => failure.code, 'code', code);

void main() {
  late _MockAuthGateway auth;
  late _MockProfileGateway profiles;
  late FirebaseAuthRepository repository;

  setUpAll(() {
    registerFallbackValue(_profile());
  });

  setUp(() {
    auth = _MockAuthGateway();
    profiles = _MockProfileGateway();
    repository = FirebaseAuthRepository(auth, profiles);
  });

  group('session', () {
    test('authStateChanges forwards the gateway stream', () async {
      when(() => auth.authStateChanges())
          .thenAnswer((_) => Stream.value(_passwordAccount));

      expect(await repository.authStateChanges().first, _passwordAccount);
    });

    test('signInEmail trims and lowercases the email', () async {
      when(
        () => auth.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenAnswer((_) async {});

      await repository.signInEmail(
        email: '  Moeen@Email.com ',
        password: 'secret123',
      );

      verify(
        () => auth.signInWithEmail(
          email: 'moeen@email.com',
          password: 'secret123',
        ),
      ).called(1);
    });

    test('sendPasswordReset trims and lowercases the email', () async {
      when(() => auth.sendPasswordResetEmail(any())).thenAnswer((_) async {});

      await repository.sendPasswordReset(' Moeen@Email.com ');

      verify(() => auth.sendPasswordResetEmail('moeen@email.com')).called(1);
    });

    test('signOut forwards to the gateway', () async {
      when(() => auth.signOut()).thenAnswer((_) async {});

      await repository.signOut();

      verify(() => auth.signOut()).called(1);
    });
  });

  group('error mapping', () {
    test('wrong password becomes wrongCredentials', () async {
      when(
        () => auth.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const AuthGatewayException('wrong-password'));

      await expectLater(
        repository.signInEmail(email: 'moeen@email.com', password: 'bad'),
        throwsA(_failure(AuthFailureCode.wrongCredentials)),
      );
    });

    test('email already in use maps to emailAlreadyInUse', () async {
      when(
        () => auth.signUpWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const AuthGatewayException('email-already-in-use'));

      await expectLater(
        repository.signUpEmail(email: 'moeen@email.com', password: 'secret123'),
        throwsA(_failure(AuthFailureCode.emailAlreadyInUse)),
      );
    });

    test('cancelled Google flow stays cancelled', () async {
      when(() => auth.signInWithGoogle())
          .thenThrow(const AuthFailure(AuthFailureCode.cancelled));

      await expectLater(
        repository.signInGoogle(),
        throwsA(_failure(AuthFailureCode.cancelled)),
      );
    });

    test('network-request-failed maps to network', () async {
      when(
        () => auth.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const AuthGatewayException('network-request-failed'));

      await expectLater(
        repository.signInEmail(email: 'moeen@email.com', password: 'secret123'),
        throwsA(_failure(AuthFailureCode.network)),
      );
    });

    test('operation-not-allowed is not reported as unavailable', () async {
      when(
        () => auth.signUpWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(const AuthGatewayException('operation-not-allowed'));

      await expectLater(
        repository.signUpEmail(email: 'moeen@email.com', password: 'secret123'),
        throwsA(_failure(AuthFailureCode.unknown)),
      );
    });

    test('unexpected exception maps to unknown', () async {
      when(
        () => auth.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        ),
      ).thenThrow(StateError('boom'));

      await expectLater(
        repository.signInEmail(email: 'moeen@email.com', password: 'secret123'),
        throwsA(_failure(AuthFailureCode.unknown)),
      );
    });
  });

  group('profile creation', () {
    test('writes the profile through the gateway', () async {
      final profile = _profile();
      when(() => profiles.createProfile(any())).thenAnswer((_) async {});

      await repository.createProfile(profile);

      verify(() => profiles.createProfile(profile)).called(1);
    });

    test('taken username becomes usernameTaken', () async {
      when(() => profiles.createProfile(any()))
          .thenThrow(const UsernameTakenException('moeen_dev'));

      await expectLater(
        repository.createProfile(_profile()),
        throwsA(_failure(AuthFailureCode.usernameTaken)),
      );
    });

    test('invalid username never reaches the gateway', () async {
      await expectLater(
        repository.createProfile(_profile(username: 'Bad Name')),
        throwsA(_failure(AuthFailureCode.invalidUsername)),
      );

      verifyNever(() => profiles.createProfile(any()));
    });

    test('availability check normalizes the username', () async {
      when(() => profiles.isUsernameAvailable('moeen_dev'))
          .thenAnswer((_) async => true);

      expect(await repository.isUsernameAvailable(' Moeen_Dev '), isTrue);
      verify(() => profiles.isUsernameAvailable('moeen_dev')).called(1);
    });

    test('permission-denied becomes permissionDenied', () async {
      when(() => profiles.createProfile(any())).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );

      await expectLater(
        repository.createProfile(_profile()),
        throwsA(_failure(AuthFailureCode.permissionDenied)),
      );
    });

    test('Firestore network failures become network', () async {
      for (final code in ['unavailable', 'deadline-exceeded']) {
        when(
          () => profiles.createProfile(any()),
        ).thenThrow(FirebaseException(plugin: 'cloud_firestore', code: code));

        await expectLater(
          repository.createProfile(_profile()),
          throwsA(_failure(AuthFailureCode.network)),
        );
      }
    });

    test('unknown Firestore failure becomes unknown', () async {
      when(() => profiles.createProfile(any())).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'internal'),
      );

      await expectLater(
        repository.createProfile(_profile()),
        throwsA(_failure(AuthFailureCode.unknown)),
      );
    });

    test('unavailable repository is reserved for uninitialized Firebase', () {
      const unavailable = UnavailableAuthRepository();

      expect(
        () => unavailable.createProfile(_profile()),
        throwsA(_failure(AuthFailureCode.unavailable)),
      );
    });
  });

  group('delete account', () {
    test('removes username claim, profile and auth user in order', () async {
      when(() => auth.currentAccount).thenReturn(_passwordAccount);
      when(() => profiles.fetchProfile('uid-1'))
          .thenAnswer((_) async => _profile());
      when(
        () => profiles.deleteProfile(
          uid: any(named: 'uid'),
          usernameLower: any(named: 'usernameLower'),
        ),
      ).thenAnswer((_) async {});
      when(() => auth.deleteCurrentUser()).thenAnswer((_) async {});

      await repository.deleteAccount();

      verifyInOrder([
        () => profiles.fetchProfile('uid-1'),
        () => profiles.deleteProfile(uid: 'uid-1', usernameLower: 'moeen_dev'),
        () => auth.deleteCurrentUser(),
      ]);
    });

    test('keeps the auth user when Firestore cleanup fails', () async {
      when(() => auth.currentAccount).thenReturn(_passwordAccount);
      when(() => profiles.fetchProfile('uid-1'))
          .thenAnswer((_) async => _profile());
      when(
        () => profiles.deleteProfile(
          uid: any(named: 'uid'),
          usernameLower: any(named: 'usernameLower'),
        ),
      ).thenThrow(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      );

      await expectLater(
        repository.deleteAccount(),
        throwsA(_failure(AuthFailureCode.permissionDenied)),
      );
      verifyNever(() => auth.deleteCurrentUser());
    });
  });

  group('reauthentication', () {
    test('password accounts confirm with the password', () async {
      when(() => auth.currentAccount).thenReturn(_passwordAccount);
      when(() => auth.reauthenticateWithPassword(any()))
          .thenAnswer((_) async {});

      await repository.reauthenticate(password: 'secret123');

      verify(() => auth.reauthenticateWithPassword('secret123')).called(1);
    });

    test('Google accounts confirm with Google', () async {
      when(() => auth.currentAccount).thenReturn(_googleAccount);
      when(() => auth.reauthenticateWithGoogle()).thenAnswer((_) async {});

      await repository.reauthenticate();

      verify(() => auth.reauthenticateWithGoogle()).called(1);
      verifyNever(() => auth.reauthenticateWithPassword(any()));
    });

    test('password accounts without a password fail safely', () async {
      when(() => auth.currentAccount).thenReturn(_passwordAccount);

      await expectLater(
        repository.reauthenticate(),
        throwsA(_failure(AuthFailureCode.requiresRecentLogin)),
      );
    });
  });
}
