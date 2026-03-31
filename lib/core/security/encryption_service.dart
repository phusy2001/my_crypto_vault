import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:encrypt/encrypt.dart';

/// AES-256-CBC encryption service.
///
/// SECURITY NOTE: Private keys and seed phrases MUST always pass through
/// this service before being persisted anywhere. Never store plaintext keys.
class EncryptionService {
  static const int _keyLength = 32; // 256-bit AES key
  static const int _ivLength = 16;  // 128-bit IV

  /// Encrypts [plaintext] using AES-256-CBC.
  ///
  /// Returns a Base64-encoded string of [iv + ciphertext] concatenated,
  /// so the IV is stored alongside the ciphertext for decryption.
  String encrypt(String plaintext, String base64Key) {
    final keyBytes = base64Decode(base64Key);
    assert(keyBytes.length == _keyLength, 'AES key must be 256-bit (32 bytes)');

    final iv = IV.fromSecureRandom(_ivLength);
    final encrypter = Encrypter(AES(Key(keyBytes), mode: AESMode.cbc));
    final encrypted = encrypter.encrypt(plaintext, iv: iv);

    // Prepend IV to ciphertext so we can recover it during decryption
    final combined = Uint8List(_ivLength + encrypted.bytes.length)
      ..setRange(0, _ivLength, iv.bytes)
      ..setRange(_ivLength, _ivLength + encrypted.bytes.length, encrypted.bytes);

    return base64Encode(combined);
  }

  /// Decrypts a Base64-encoded [ciphertext] (iv + encrypted data).
  String decrypt(String ciphertext, String base64Key) {
    final keyBytes = base64Decode(base64Key);
    assert(keyBytes.length == _keyLength, 'AES key must be 256-bit (32 bytes)');

    final combined = base64Decode(ciphertext);
    final ivBytes = combined.sublist(0, _ivLength);
    final encryptedBytes = combined.sublist(_ivLength);

    final iv = IV(Uint8List.fromList(ivBytes));
    final encrypter = Encrypter(AES(Key(keyBytes), mode: AESMode.cbc));

    return encrypter.decrypt(Encrypted(Uint8List.fromList(encryptedBytes)), iv: iv);
  }

  /// Generates a cryptographically secure 256-bit (32-byte) random key.
  /// Returns the key as a Base64-encoded string.
  String generateSecureKey() {
    final random = Random.secure();
    final keyBytes = Uint8List.fromList(
      List.generate(_keyLength, (_) => random.nextInt(256)),
    );
    return base64Encode(keyBytes);
  }
}
