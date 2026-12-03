import 'dart:convert';

import 'package:crypto/crypto.dart';

/// Salted SHA-256 for the on-device demo accounts. Demo passwords never leave
/// the device, but they are still not stored in plain text.
String hashDemoPassword(String email, String password) {
  final salt = 'maxx-demo:${email.trim().toLowerCase()}';
  return sha256.convert(utf8.encode('$salt:$password')).toString();
}
