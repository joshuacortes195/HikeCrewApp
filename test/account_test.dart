import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/models/account_rules.dart';
import 'package:hike_crew/models/auth_errors.dart';

// week 3: checks the sign up box rules
void main() {
  group('sign up rules', () {
    test('email has to look like an email', () {
      expect(checkEmail('josh@mail.com'), isNull);
      expect(checkEmail('josh@mail'), isNotNull);
      expect(checkEmail('joshmail.com'), isNotNull);
      expect(checkEmail(''), isNotNull);
    });

    test('name cannot be empty', () {
      expect(checkName('  '), isNotNull);
      expect(checkName('Juan'), isNull);
    });

    test('emails are saved lowercase so duplicates are caught', () {
      expect(cleanEmail('  Josh@Mail.com '), 'josh@mail.com');
    });

    // week 4: firebase needs 6 or more characters
    test('password needs at least 6 characters', () {
      expect(checkPassword(''), isNotNull);
      expect(checkPassword('12345'), isNotNull);
      expect(checkPassword('123456'), isNull);
    });
  });

  // week 4: firebase error codes turn into plain messages
  group('auth messages', () {
    test('bad log in says wrong email or password', () {
      expect(authMessage('invalid-credential'), 'Wrong email or password');
      expect(authMessage('wrong-password'), 'Wrong email or password');
    });

    test('taken email says so', () {
      expect(authMessage('email-already-in-use'), contains('already in use'));
    });

    test('unknown codes get a general message', () {
      expect(authMessage('something-new'), 'Something went wrong. Try again.');
    });
  });
}
