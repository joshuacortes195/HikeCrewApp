// week 3: sign up and log in checks, each returns an error or null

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

// week 4: firebase needs at least 6 characters
String? checkPassword(String? value) {
  final password = value ?? '';
  if (password.isEmpty) return 'Enter your password';
  if (password.length < 6) return 'Use at least 6 characters';
  return null;
}

// emails are saved lowercase so case doesn't matter
String cleanEmail(String email) => email.trim().toLowerCase();
