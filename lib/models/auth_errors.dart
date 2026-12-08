// week 4: turns firebase's error codes into plain messages for the login, sign up and reset screens
String authMessage(String code) {
  switch (code) {
    // firebase now says invalid-credential for both, so nobody can tell which part was wrong
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Wrong email or password';
    case 'email-already-in-use':
      return 'That email is already in use. Try logging in.';
    case 'invalid-email':
      return 'That email doesn\'t look right';
    case 'weak-password':
      return 'Pick a stronger password, at least 6 characters';
    case 'user-disabled':
      return 'This account has been turned off';
    case 'too-many-requests':
      return 'Too many tries. Wait a minute and try again.';
    case 'network-request-failed':
      return 'No internet connection. Check it and try again.';
    default:
      return 'Something went wrong. Try again.';
  }
}
