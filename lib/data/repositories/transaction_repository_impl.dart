import 'package:web3dart/web3dart.dart' hide Transaction;

import '../../core/constants/chain_config.dart';
import '../../core/security/key_manager.dart';
import '../../domain/entities/transaction.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/blockchain/ethereum_service.dart';
import '../datasources/local/hive_datasource.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final KeyManager _keyManager;
  final HiveDatasource _hiveDatasource;

  // One EthereumService per active chain; expanded as chains are added
  late final EthereumService _ethService;

  TransactionRepositoryImpl({
    required KeyManager keyManager,
    required HiveDatasource hiveDatasource,
  }) : _keyManager = keyManager,
       _hiveDatasource = hiveDatasource {
    _ethService = EthereumService(chain: ChainId.ethereum);
  }

  @override
  Future<List<Transaction>> getHistory({int limit = 20, int offset = 0}) async {
    final models = await _hiveDatasource.getTransactions(
      limit: limit,
      offset: offset,
    );
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<double> estimateFee({
    required String toAddress,
    required double amount,
    required String tokenSymbol,
  }) async {
    final fromAddress = await _keyManager.getWalletAddress();
    if (fromAddress == null) throw StateError('No wallet');

    final amountWei =
        EtherAmount.fromBigInt(
          EtherUnit.wei,
          BigInt.from((amount * 1e18).toInt()),
        ).getInWei;

    return _ethService.estimateGas(
      fromAddress: fromAddress,
      toAddress: toAddress,
      amountWei: amountWei,
    );
  }

  @override
  Future<Transaction> sendTransaction({
    required String toAddress,
    required double amount,
    required String tokenSymbol,
  }) async {
    final fromAddress = await _keyManager.getWalletAddress();
    if (fromAddress == null) throw StateError('No wallet');

    final amountWei =
        EtherAmount.fromBigInt(
          EtherUnit.wei,
          BigInt.from((amount * 1e18).toInt()),
        ).getInWei;

    final fee = await _ethService.estimateGas(
      fromAddress: fromAddress,
      toAddress: toAddress,
      amountWei: amountWei,
    );

    // withPrivateKey ensures the raw key never leaves KeyManager
    final txHash = await _keyManager.withPrivateKey(
      (key) => _ethService.sendTransaction(
        fromAddress: fromAddress,
        toAddress: toAddress,
        amountWei: amountWei,
        withKey: () async => key,
      ),
    );

    final tx = Transaction(
      hash: txHash,
      fromAddress: fromAddress,
      toAddress: toAddress,
      amount: amount,
      symbol: tokenSymbol,
      feeEth: fee,
      status: TransactionStatus.pending,
      type: TransactionType.send,
      timestamp: DateTime.now(),
    );

    await saveTransaction(tx);
    return tx;
  }

  @override
  Future<void> saveTransaction(Transaction transaction) =>
      _hiveDatasource.saveTransaction(TransactionModel.fromEntity(transaction));
}
