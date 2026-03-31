import '../../entities/transaction.dart';
import '../../repositories/transaction_repository.dart';

class SendTransactionParams {
  final String toAddress;
  final double amount;
  final String tokenSymbol;

  const SendTransactionParams({
    required this.toAddress,
    required this.amount,
    required this.tokenSymbol,
  });
}

class SendTransactionUseCase {
  final TransactionRepository _repository;
  const SendTransactionUseCase(this._repository);

  Future<Transaction> call(SendTransactionParams params) =>
      _repository.sendTransaction(
        toAddress: params.toAddress,
        amount: params.amount,
        tokenSymbol: params.tokenSymbol,
      );
}
