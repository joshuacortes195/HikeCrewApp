import 'package:flutter_test/flutter_test.dart';
import 'package:hike_crew/models/account_rules.dart';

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
  });
}
