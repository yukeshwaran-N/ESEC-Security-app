import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';

class TokenService {
  // Generate a unique token based on student ID and timestamp
  static String generateToken(String studentId) {
    final now = DateTime.now();
    
    // Create a more unique string combining:
    // - Student ID
    // - Current timestamp (milliseconds)
    // - Random salt
    // - Random UUID fragment
    final uniqueString = '$studentId-${now.millisecondsSinceEpoch}-${_generateSalt()}-${_generateUUID()}';
    
    // Create SHA256 hash
    final bytes = utf8.encode(uniqueString);
    final hash = sha256.convert(bytes);
    
    // Return full hash as token (not truncated)
    return hash.toString();
  }

  // Generate random salt
  static String _generateSalt() {
    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    return base64Url.encode(salt);
  }

  // Generate a random UUID-like string
  static String _generateUUID() {
    final random = Random.secure();
    final bytes = List<int>.generate(16, (_) => random.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  // Validate if token is still valid (within 5-minute window)
  static bool isTokenValid(String token, String studentId, DateTime timestamp) {
    final timeDiff = DateTime.now().difference(timestamp).inMinutes;
    return timeDiff <= 5;
  }
}
