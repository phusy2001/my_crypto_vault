import '../../entities/transaction.dart';
import '../../repositories/transaction_repository.dart';

class GetTransactionHistoryUseCase {
  final TransactionRepository _repository;
  const GetTransactionHistoryUseCase(this._repository);

  Future<List<Transaction>> call({int limit = 20, int offset = 0}) =>
      _repository.getHistory(limit: limit, offset: offset);
}
