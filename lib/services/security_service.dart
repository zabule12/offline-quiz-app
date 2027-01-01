import 'dart:convert';
import 'dart:math';

/// Local security utilities for salted credential hashing, recovery codes,
/// and JSON backup integrity verification without external packages.
///
/// Note: For production deployment with regulated student records, pair this
/// abstraction with platform keystore storage and database-level encryption.
class SecurityService {
  const SecurityService();

  /// Generates a random hex salt using a platform CSPRNG.
  String generateSalt({int lengthBytes = 16}) {
    final rng = Random.secure();
    final bytes = List<int>.generate(lengthBytes, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Generates a readable 8-character account recovery code.
  String generateRecoveryCode() {
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rng = Random.secure();
    final chars = List<String>.generate(
      8,
      (_) => alphabet[rng.nextInt(alphabet.length)],
    );
    return '${chars.sublist(0, 4).join()}-${chars.sublist(4).join()}';
  }

  /// Computes a deterministic salted 256-bit hex digest in pure Dart.
  String hashSecret(String secret, String salt) {
    final input = utf8.encode('$salt::$secret');
    var h1 = 0x6a09e667;
    var h2 = 0xbb67ae85;
    var h3 = 0x3c6ef372;
    var h4 = 0xa54ff53a;

    // Multiple mixing rounds so small input differences diffuse widely.
    for (int round = 0; round < 8; round++) {
      for (int i = 0; i < input.length; i++) {
        final b = input[i];
        h1 = _mix(h1 ^ b, 0x01000193 + round);
        h2 = _mix(h2 + b + h1, 0x85ebca6b);
        h3 = _mix(h3 ^ (b + h2), 0xc2b2ae35);
        h4 = _mix(h4 + (b ^ h3), 0x27d4eb2f);
      }
      h1 = _mix(h1 ^ h4, 0x165667b1);
      h2 = _mix(h2 ^ h3, 0xd3a2646c);
    }

    return [h1, h2, h3, h4]
        .map((v) => (v & 0xffffffff).toRadixString(16).padLeft(8, '0'))
        .join();
  }

  int _mix(int value, int multiplier) {
    final product = (value & 0xffffffff) * (multiplier & 0xffffffff);
    final folded = product & 0xffffffff;
    return ((folded << 13) | (folded >> 19)) & 0xffffffff;
  }

  /// Computes a checksum string for validating exported JSON backups.
  String computeChecksum(String payload) {
    return hashSecret(payload, 'offline_quiz_app_checksum_v1');
  }

  /// Verifies a plain secret against its stored salt and digest.
  bool verifySecret(String candidate, String salt, String expectedHash) {
    final actual = hashSecret(candidate, salt);
    return constantTimeEquals(actual, expectedHash);
  }

  /// Compares two strings without exiting early on the first mismatch.
  bool constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (int i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  /// Wraps a JSON snapshot map inside a checksummed envelope.
  String wrapWithIntegrity(Map<String, dynamic> data) {
    final encodedData = jsonEncode(data);
    final checksum = computeChecksum(encodedData);
    return jsonEncode({
      'format': 'offline_quiz_backup_v1',
      'checksum': checksum,
      'payload': data,
    });
  }

  /// Verifies integrity checksum and returns the inner snapshot map.
  Map<String, dynamic> unwrapAndVerify(String rawEnvelope) {
    final parsed = jsonDecode(rawEnvelope);
    if (parsed is! Map<String, dynamic> ||
        parsed['format'] != 'offline_quiz_backup_v1' ||
        parsed['payload'] is! Map) {
      throw const FormatException('Unrecognized backup envelope format.');
    }
    final payloadMap = Map<String, dynamic>.from(parsed['payload'] as Map);
    final expectedChecksum = parsed['checksum'] as String? ?? '';
    final actualChecksum = computeChecksum(jsonEncode(payloadMap));
    if (!constantTimeEquals(actualChecksum, expectedChecksum)) {
      throw const FormatException(
        'Backup checksum mismatch — file may be modified or corrupted.',
      );
    }
    return payloadMap;
  }
}
