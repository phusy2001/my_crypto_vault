import '../entities/transaction.dart';

abstract class TransactionRepository {
  /// Returns cached transaction history for the current wallet.
  Future<List<Transaction>> getHistory({int limit = 20, int offset = 0});

  /// Broadcasts a signed transaction to the network.
  /// [toAddress] — recipient
  /// [amount] — in token units (not wei)
  /// [tokenSymbol] — e.g. "ETH", "BNB"
  Future<Transaction> sendTransaction({
    required String toAddress,
    required double amount,
    required String tokenSymbol,
  });

  /// Estimates the gas fee for a pending transaction.
  Future<double> estimateFee({
    required String toAddress,
    required double amount,
    required String tokenSymbol,
  });

  /// Saves a completed transaction to local history.
  Future<void> saveTransaction(Transaction transaction);
}
