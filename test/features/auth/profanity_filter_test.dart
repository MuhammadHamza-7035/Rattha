import 'package:flutter_test/flutter_test.dart';
import 'package:rattha/features/auth/domain/profanity_filter.dart';

void main() {
  final filter = ProfanityFilter.fromText(
    '# comment line\n'
    'fuck\n'
    'shit\n'
    'ass\n'
    'bitch\n'
    'retard\n',
  );

  test('flags plain blocked words', () {
    expect(filter.isProfane('fuck'), isTrue);
    expect(filter.isProfane('FUCK'), isTrue);
    expect(filter.isProfane('you are a bitch'), isTrue);
    expect(filter.isProfane('retarded'), isTrue);
  });

  test('flags leetspeak and separator obfuscation', () {
    expect(filter.isProfane('sh1t'), isTrue);
    expect(filter.isProfane('a55'), isTrue);
    expect(filter.isProfane('f_u_c_k'), isTrue);
    expect(filter.isProfane('f.u.c.k'), isTrue);
    expect(filter.isProfane('f u c k'), isTrue);
    expect(filter.isProfane('b1tch'), isTrue);
  });

  test('does not flag innocent usernames', () {
    expect(filter.isProfane('moeen_dev'), isFalse);
    expect(filter.isProfane('class'), isFalse);
    expect(filter.isProfane('hello'), isFalse);
    expect(filter.isProfane('assassin'), isFalse);
    expect(filter.isProfane('study_hard'), isFalse);
  });

  test('empty filter flags nothing', () {
    final empty = ProfanityFilter(const []);
    expect(empty.isEmpty, isTrue);
    expect(empty.isProfane('fuck'), isFalse);
  });

  test('comments and blank lines are ignored', () {
    final parsed = ProfanityFilter.fromText('# nope\n\nshit\n');
    expect(parsed.isProfane('shit'), isTrue);
    expect(parsed.isProfane('nope'), isFalse);
  });
}
