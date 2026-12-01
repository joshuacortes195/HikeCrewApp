import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

// week 3: turns passwords into salted sha 256 hashes so the real password is never saved
// accounts only live on this phone, there's no server, so this keeps the database safe if someone opens it

// makes a random salt for each new account, so two people with the same password get different hashes
String newSalt() {
  final random = Random.secure();
  final bytes = List<int>.generate(16, (_) => random.nextInt(256));
  return base64Url.encode(bytes);
}

// mixes the salt and password together and hashes them
String hashPassword(String password, String salt) {
  final bytes = utf8.encode('$salt$password');
  return sha256.convert(bytes).toString();
}

// checks a typed password against the saved hash at log in
bool passwordMatches(String password, String salt, String savedHash) {
  // sample crew have no password, so they can't log in
  if (salt.isEmpty || savedHash.isEmpty) return false;
  return hashPassword(password, salt) == savedHash;
}
