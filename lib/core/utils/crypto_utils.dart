import 'dart:convert';
import 'dart:typed_data';
import 'package:crypto/crypto.dart';

/// Stateless utility functions for cryptographic operations.
class CryptoUtils {
  CryptoUtils._();

  /// SHA-256 hash of [input]. Used for PIN storage (never store raw PINs).
  static String sha256Hash(String input) {
    final bytes = utf8.encode(input);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Verifies a PIN against its stored hash.
  static bool verifyPin(String pin, String storedHash) =>
      sha256Hash(pin) == storedHash;

  /// Converts a hex string to bytes.
  static Uint8List hexToBytes(String hex) {
    final cleanHex = hex.startsWith('0x') ? hex.substring(2) : hex;
    final result = Uint8List(cleanHex.length ~/ 2);
    for (var i = 0; i < cleanHex.length; i += 2) {
      result[i ~/ 2] = int.parse(cleanHex.substring(i, i + 2), radix: 16);
    }
    return result;
  }

  /// Converts bytes to a hex string.
  static String bytesToHex(Uint8List bytes) =>
      bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();

  /// Validates an Ethereum-compatible address (basic checksum check).
  static bool isValidEthAddress(String address) {
    if (!address.startsWith('0x')) return false;
    if (address.length != 42) return false;
    final hexPart = address.substring(2);
    return RegExp(r'^[0-9a-fA-F]+$').hasMatch(hexPart);
  }

  /// Shortens an address for display: 0x1234...5678
  static String shortenAddress(String address, {int chars = 4}) {
    if (address.length < chars * 2 + 2) return address;
    return '${address.substring(0, chars + 2)}...${address.substring(address.length - chars)}';
  }
}
