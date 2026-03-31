import '../entities/wallet.dart';
import '../entities/token.dart';

/// Contract that data layer must fulfil.
/// Domain layer depends only on this interface — never on the impl.
abstract class WalletRepository {
  /// Returns true if a wallet has been created/imported on this device.
  Future<bool> hasWallet();

  /// Creates a new wallet from a freshly generated seed phrase.
  /// Returns the [Wallet] entity on success.
  Future<Wallet> createWallet({required String name});

  /// Imports an existing wallet from a 12/24-word mnemonic.
  Future<Wallet> importFromSeedPhrase({
    required String seedPhrase,
    required String name,
  });

  /// Imports an existing wallet from a raw private key hex string.
  Future<Wallet> importFromPrivateKey({
    required String privateKey,
    required String name,
  });

  /// Retrieves the current wallet metadata (does NOT return private key).
  Future<Wallet?> getWallet();

  /// Returns the token list with live balances for the current wallet.
  Future<List<Token>> getTokenBalances();

  /// Deletes all wallet data from secure storage.
  Future<void> deleteWallet();

  /// Persists the set of token IDs the user has marked as favourite.
  Future<void> saveFavoriteTokenIds(Set<String> ids);

  /// Returns the persisted set of favourite token IDs.
  Future<Set<String>> getFavoriteTokenIds();
}
