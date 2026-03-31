import '../../entities/wallet.dart';
import '../../repositories/wallet_repository.dart';

class GetWalletUseCase {
  final WalletRepository _repository;
  const GetWalletUseCase(this._repository);

  Future<Wallet?> call() => _repository.getWallet();
}
