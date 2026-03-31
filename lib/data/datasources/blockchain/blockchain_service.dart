/// Abstract blockchain service contract.
/// Factory pattern: each chain implements this interface.
///
/// SECURITY: signTransaction() accepts only the private key via a callback
/// ([withKey]) rather than a plain String to discourage key retention.
abstract class BlockchainService {
  /// Returns the native coin balance in ether/BNB/MATIC units.
  Future<double> getBalance(String address);

  /// Estimates transaction fee in the chain's native coin.
  Future<double> estimateGas({
    required String fromAddress,
    required String toAddress,
    required BigInt amountWei,
  });

  /// Signs and broadcasts a transaction. The private key is passed via
  /// [withKey] callback from [KeyManager] so it is never retained here.
  Future<String> sendTransaction({
    required String fromAddress,
    required String toAddress,
    required BigInt amountWei,
    required Future<String> Function() withKey,
  });
}
