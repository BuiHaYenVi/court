import 'dart:convert';

import 'package:crypto/crypto.dart';

class PasswordHasher {
  const PasswordHasher({required String salt}) : _salt = salt;

  final String _salt;

  String hash(String plainPassword) {
    final List<int> bytes = utf8.encode('$_salt:$plainPassword');
    return sha256.convert(bytes).toString();
  }

  bool verify(String plainPassword, String expectedHash) {
    final String actual = hash(plainPassword);
    if (actual.length != expectedHash.length) {
      return false;
    }
    int diff = 0;
    for (int i = 0; i < actual.length; i++) {
      diff |= actual.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }
}
