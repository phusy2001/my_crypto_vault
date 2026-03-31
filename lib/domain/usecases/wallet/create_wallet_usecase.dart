import '../../entities/wallet.dart';
import '../../repositories/wallet_repository.dart';

class CreateWalletUseCase {
  final WalletRepository _repository;
  const CreateWalletUseCase(this._repository);

  Future<Wallet> call({required String name}) =>
      _repository.createWallet(name: name);
}
