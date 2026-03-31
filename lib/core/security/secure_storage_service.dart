import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Wraps FlutterSecureStorage to provide a typed interface for
/// storing sensitive values (encrypted keys, PIN hash, etc.).
///
/// Data is backed by Keychain (iOS) and Keystore (Android).
/// NEVER store raw private keys or seed phrases — always encrypt first.
class SecureStorageService {
  final FlutterSecureStorage _storage;

  SecureStorageService()
      : _storage = const FlutterSecureStorage(
          // Android: encrypt data at rest with AES-256
          aOptions: AndroidOptions(encryptedSharedPreferences: true),
          // iOS: data accessible only when device is unlocked
          iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
        );

  Future<void> write({required String key, required String value}) =>
      _storage.write(key: key, value: value);

  Future<String?> read({required String key}) => _storage.read(key: key);

  Future<void> delete({required String key}) => _storage.delete(key: key);

  Future<void> deleteAll() => _storage.deleteAll();

  Future<bool> containsKey({required String key}) =>
      _storage.containsKey(key: key);
}
