// week 3: the checks for the sign up and log in boxes, each one hands back the error to show or null if it's fine

// name can't be empty
String? checkName(String? value) {
  if (value == null || value.trim().isEmpty) return 'Tell the crew your name';
  return null;
}

// email has to look like name@site.com
String? checkEmail(String? value) {
  final email = (value ?? '').trim();
  if (email.isEmpty) return 'Enter your email';
  final looksRight = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
  return looksRight ? null : 'That email doesn\'t look right';
}

// emails are saved lowercase so Josh@Mail.com and josh@mail.com are the same account
String cleanEmail(String email) => email.trim().toLowerCase();
