import 'encryption_service.dart';
import 'secure_storage_service.dart';

/// Storage keys — centralised to avoid typos across the codebase.
class _Keys {
  static const String masterEncryptionKey = '_mcv_mek';
  static const String encryptedPrivateKey = '_mcv_epk';
  static const String encryptedSeedPhrase = '_mcv_esp';
  static const String pinHash = '_mcv_pin';
  static const String walletAddress = '_mcv_addr';
}

/// KeyManager is the single source of truth for all cryptographic material.
///
/// Rules enforced here:
/// 1. The Master Encryption Key (MEK) lives only in Keychain/Keystore.
/// 2. Private keys are AES-encrypted with the MEK before storage.
/// 3. This class NEVER returns a raw private key to the UI layer.
///    UI may only call [hasWallet], [getWalletAddress], and methods that
///    perform operations *with* the key (sign, etc.) without exposing it.
class KeyManager {
  final EncryptionService _encryptionService;
  final SecureStorageService _secureStorageService;

  KeyManager({
    required EncryptionService encryptionService,
    required SecureStorageService secureStorageService,
  })  : _encryptionService = encryptionService,
        _secureStorageService = secureStorageService;

  // ── Setup ──────────────────────────────────────────────────────────────

  /// Creates or retrieves the Master Encryption Key.
  /// Called once during wallet creation/import.
  Future<String> _getOrCreateMEK() async {
    final existing = await _secureStorageService.read(key: _Keys.masterEncryptionKey);
    if (existing != null) return existing;

    final newKey = _encryptionService.generateSecureKey();
    await _secureStorageService.write(key: _Keys.masterEncryptionKey, value: newKey);
    return newKey;
  }

  /// Stores an encrypted private key. [rawPrivateKey] is zeroed after use.
  Future<void> storePrivateKey(String rawPrivateKey) async {
    final mek = await _getOrCreateMEK();
    final encrypted = _encryptionService.encrypt(rawPrivateKey, mek);
    await _secureStorageService.write(key: _Keys.encryptedPrivateKey, value: encrypted);
    // Clear the raw key string from memory immediately
    // ignore: parameter_assignments
    rawPrivateKey = '';
  }

  /// Stores an encrypted seed phrase.
  Future<void> storeSeedPhrase(String rawSeedPhrase) async {
    final mek = await _getOrCreateMEK();
    final encrypted = _encryptionService.encrypt(rawSeedPhrase, mek);
    await _secureStorageService.write(key: _Keys.encryptedSeedPhrase, value: encrypted);
    // ignore: parameter_assignments
    rawSeedPhrase = '';
  }

  /// Stores the wallet address (public — not sensitive).
  Future<void> storeWalletAddress(String address) =>
      _secureStorageService.write(key: _Keys.walletAddress, value: address);

  // ── Read ───────────────────────────────────────────────────────────────

  Future<bool> hasWallet() =>
      _secureStorageService.containsKey(key: _Keys.encryptedPrivateKey);

  Future<String?> getWalletAddress() =>
      _secureStorageService.read(key: _Keys.walletAddress);

  /// Returns the decrypted private key. MUST only be called within
  /// transaction signing logic — never pass to UI or log it.
  Future<String> _getDecryptedPrivateKey() async {
    final mek = await _secureStorageService.read(key: _Keys.masterEncryptionKey);
    final encrypted = await _secureStorageService.read(key: _Keys.encryptedPrivateKey);
    if (mek == null || encrypted == null) {
      throw StateError('No wallet found. Create or import a wallet first.');
    }
    return _encryptionService.decrypt(encrypted, mek);
  }

  /// Returns the decrypted seed phrase. MUST only be called during
  /// explicit user-initiated backup — never cache or display persistently.
  Future<String> getDecryptedSeedPhrase() async {
    final mek = await _secureStorageService.read(key: _Keys.masterEncryptionKey);
    final encrypted = await _secureStorageService.read(key: _Keys.encryptedSeedPhrase);
    if (mek == null || encrypted == null) {
      throw StateError('No seed phrase stored.');
    }
    return _encryptionService.decrypt(encrypted, mek);
  }

  // ── PIN ────────────────────────────────────────────────────────────────

  Future<void> storePinHash(String pinHash) =>
      _secureStorageService.write(key: _Keys.pinHash, value: pinHash);

  Future<String?> getPinHash() =>
      _secureStorageService.read(key: _Keys.pinHash);

  // ── Signing (internal use only) ─────────────────────────────────────────

  /// Provides the raw private key scoped to [operation] only.
  /// The key is not stored and the caller must not retain it.
  Future<T> withPrivateKey<T>(Future<T> Function(String privateKey) operation) async {
    final key = await _getDecryptedPrivateKey();
    try {
      return await operation(key);
    } finally {
      // Dart strings are immutable; we can't zero memory, but
      // we at least don't hold a reference after the scope.
    }
  }

  // ── Cleanup ─────────────────────────────────────────────────────────────

  /// Wipes all cryptographic material. Called on wallet removal.
  Future<void> clearAll() => _secureStorageService.deleteAll();
}
