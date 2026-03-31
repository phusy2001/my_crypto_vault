import 'package:bip32/bip32.dart' as bip32;
import 'package:bip39/bip39.dart' as bip39;
import 'package:hex/hex.dart';
import 'package:web3dart/web3dart.dart' hide Wallet;

import '../../core/constants/app_constants.dart';
import '../../core/constants/chain_config.dart';
import '../../core/security/key_manager.dart';
import '../../domain/entities/token.dart';
import '../../domain/entities/wallet.dart';
import '../../domain/repositories/wallet_repository.dart';
import '../datasources/local/hive_datasource.dart';
import '../models/wallet_model.dart';

class WalletRepositoryImpl implements WalletRepository {
  final KeyManager _keyManager;
  final HiveDatasource _hiveDatasource;

  WalletRepositoryImpl({
    required KeyManager keyManager,
    required HiveDatasource hiveDatasource,
  }) : _keyManager = keyManager,
       _hiveDatasource = hiveDatasource;

  @override
  Future<bool> hasWallet() => _keyManager.hasWallet();

  @override
  Future<Wallet> createWallet({required String name}) async {
    // Generate a cryptographically secure 12-word mnemonic
    final mnemonic = bip39.generateMnemonic();
    return _importFromMnemonic(mnemonic: mnemonic, name: name);
  }

  @override
  Future<Wallet> importFromSeedPhrase({
    required String seedPhrase,
    required String name,
  }) async {
    if (!bip39.validateMnemonic(seedPhrase)) {
      throw ArgumentError('Invalid seed phrase');
    }
    return _importFromMnemonic(mnemonic: seedPhrase, name: name);
  }

  @override
  Future<Wallet> importFromPrivateKey({
    required String privateKey,
    required String name,
  }) async {
    final credentials = EthPrivateKey.fromHex(privateKey);
    final address = credentials.address.hex;

    await _keyManager.storePrivateKey(privateKey);
    await _keyManager.storeWalletAddress(address);

    final model = WalletModel(
      address: address,
      chainId: ChainId.ethereum.id,
      name: name,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _hiveDatasource.saveWalletMetadata(model);
    return model.toEntity();
  }

  @override
  Future<Wallet?> getWallet() async {
    final model = await _hiveDatasource.getWalletMetadata();
    return model?.toEntity();
  }

  @override
  Future<List<Token>> getTokenBalances() async {
    // In a production app, fetch on-chain ERC-20 balances here.
    // For scaffold: return placeholder tokens for all supported coins.
    return AppConstants.defaultCoinIds.map((id) {
      return Token(
        id: id,
        symbol: AppConstants.coinSymbols[id] ?? id.toUpperCase(),
        name: AppConstants.coinNames[id] ?? id,
        imageUrl: AppConstants.coinImageUrls[id],
      );
    }).toList();
  }

  @override
  Future<void> deleteWallet() async {
    await _keyManager.clearAll();
    await _hiveDatasource.deleteWalletMetadata();
  }

  @override
  Future<void> saveFavoriteTokenIds(Set<String> ids) =>
      _hiveDatasource.saveFavoriteTokenIds(ids);

  @override
  Future<Set<String>> getFavoriteTokenIds() =>
      _hiveDatasource.getFavoriteTokenIds();

  // ── Private ────────────────────────────────────────────────────────────────

  Future<Wallet> _importFromMnemonic({
    required String mnemonic,
    required String name,
  }) async {
    // Derive ETH private key from BIP-44 path m/44'/60'/0'/0/0
    final seed = bip39.mnemonicToSeed(mnemonic);
    final root = bip32.BIP32.fromSeed(seed);
    final child = root.derivePath("m/44'/60'/0'/0/0");
    final privateKeyHex = HEX.encode(child.privateKey!);

    final credentials = EthPrivateKey.fromHex(privateKeyHex);
    final address = credentials.address.hex;

    // Encrypt and persist — mnemonic and private key are immediately cleared
    await _keyManager.storeSeedPhrase(mnemonic);
    await _keyManager.storePrivateKey(privateKeyHex);
    await _keyManager.storeWalletAddress(address);

    final model = WalletModel(
      address: address,
      chainId: ChainId.ethereum.id,
      name: name,
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    await _hiveDatasource.saveWalletMetadata(model);
    return model.toEntity();
  }
}
