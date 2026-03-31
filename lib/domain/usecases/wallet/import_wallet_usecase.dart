import '../../entities/wallet.dart';
import '../../repositories/wallet_repository.dart';

class ImportWalletParams {
  final String name;
  final String? seedPhrase;
  final String? privateKey;

  const ImportWalletParams({
    required this.name,
    this.seedPhrase,
    this.privateKey,
  }) : assert(seedPhrase != null || privateKey != null,
            'Either seedPhrase or privateKey must be provided');
}

class ImportWalletUseCase {
  final WalletRepository _repository;
  const ImportWalletUseCase(this._repository);

  Future<Wallet> call(ImportWalletParams params) {
    if (params.seedPhrase != null) {
      return _repository.importFromSeedPhrase(
        seedPhrase: params.seedPhrase!,
        name: params.name,
      );
    }
    return _repository.importFromPrivateKey(
      privateKey: params.privateKey!,
      name: params.name,
    );
  }
}
