import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/data/password_hasher.dart';
import 'package:hike_crew/models/account_rules.dart';

// week 3: checks password hashing and the sign up box rules
void main() {
  group('password hashing', () {
    test('the hash is never the plain password', () {
      final salt = newSalt();
      final hash = hashPassword('trailmix123', salt);
      expect(hash, isNot('trailmix123'));
      expect(hash.length, 64); // sha 256 is 64 hex characters
    });

    test('the right password matches and a wrong one does not', () {
      final salt = newSalt();
      final hash = hashPassword('trailmix123', salt);
      expect(passwordMatches('trailmix123', salt, hash), true);
      expect(passwordMatches('trailmix124', salt, hash), false);
    });

    test('same password with different salts gives different hashes', () {
      final a = hashPassword('trailmix123', newSalt());
      final b = hashPassword('trailmix123', newSalt());
      expect(a, isNot(b));
    });

    test('sample crew with no saved hash can never log in', () {
      expect(passwordMatches('anything', '', ''), false);
    });
  });

  group('sign up rules', () {
    test('email has to look like an email', () {
      expect(checkEmail('josh@mail.com'), isNull);
      expect(checkEmail('josh@mail'), isNotNull);
      expect(checkEmail('joshmail.com'), isNotNull);
      expect(checkEmail(''), isNotNull);
    });

    test('password needs at least 8 characters', () {
      expect(checkPassword('1234567'), isNotNull);
      expect(checkPassword('12345678'), isNull);
    });

    test('confirm has to match the password', () {
      expect(checkConfirm('trailmix123', 'trailmix123'), isNull);
      expect(checkConfirm('trailmix12', 'trailmix123'), isNotNull);
    });

    test('name cannot be empty', () {
      expect(checkName('  '), isNotNull);
      expect(checkName('Juan'), isNull);
    });

    test('emails are saved lowercase so duplicates are caught', () {
      expect(cleanEmail('  Josh@Mail.com '), 'josh@mail.com');
    });
  });
}
