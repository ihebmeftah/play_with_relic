import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/utils/validators.dart';

void main() {
  group('Validators.emailAddress', () {
    test('accepts valid emails (surrounding spaces ignored)', () {
      expect(Validators.emailAddress('ada@example.com'), isNull);
      expect(Validators.emailAddress(' ada.l+tag@x.io '), isNull);
    });

    test('rejects empty, malformed and too long', () {
      expect(Validators.emailAddress(''), 'Enter your email');
      expect(Validators.emailAddress('ada@'), isNotNull);
      expect(Validators.emailAddress('ada.example.com'), isNotNull);
      expect(Validators.emailAddress('${'a' * 250}@x.io'), isNotNull);
    });
  });

  group('Validators.newPassword (API: 8-72 chars)', () {
    test('enforces bounds', () {
      expect(Validators.newPassword(''), 'Choose a password');
      expect(Validators.newPassword('1234567'), contains('at least 8'));
      expect(Validators.newPassword('12345678'), isNull);
      expect(Validators.newPassword('a' * 72), isNull);
      expect(Validators.newPassword('a' * 73), contains('at most 72'));
    });
  });

  test('loginPassword only requires a value up to 72 chars', () {
    expect(Validators.loginPassword('x'), isNull);
    expect(Validators.loginPassword(''), isNotNull);
    expect(Validators.loginPassword('a' * 73), isNotNull);
  });

  test('name rejects blank and > 100 chars after trimming', () {
    expect(Validators.name('   '), 'Enter your name');
    expect(Validators.name(' Ada '), isNull);
    expect(Validators.name('a' * 101), isNotNull);
    expect(Validators.name(' ${'a' * 100} '), isNull);
  });

  test('matches compares against the other value lazily', () {
    var other = 'secret-1';
    final v = Validators.matches(() => other);
    expect(v('secret-1'), isNull);
    other = 'changed';
    expect(v('secret-1'), isNotNull);
  });

  test('compose returns the first error', () {
    final v = Validators.compose([
      Validators.required('required'),
      Validators.minLength(3, 'short'),
    ]);
    expect(v(''), 'required');
    expect(v('ab'), 'short');
    expect(v('abc'), isNull);
  });

  test('passwordStrength grows with length and variety', () {
    expect(passwordStrength(''), 0);
    expect(passwordStrength('abc'), 1);
    expect(passwordStrength('abcdefgh'), 1);
    expect(passwordStrength('Abcdefghijkl'), 3);
    expect(passwordStrength('Abcdefghij1!'), 4);
  });
}
