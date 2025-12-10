import 'dart:convert';
import 'package:crypto/crypto.dart';

class PasswordUtils {
  /// Hash password using SHA-256
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Generate default password from phone number (last 6 digits)
  static String generateDefaultPassword(String phoneNumber) {
    if (phoneNumber.length < 6) {
      return phoneNumber;
    }
    return phoneNumber.substring(phoneNumber.length - 6);
  }

  /// Verify password
  static bool verifyPassword(String password, String hashedPassword) {
    return hashPassword(password) == hashedPassword;
  }
}

