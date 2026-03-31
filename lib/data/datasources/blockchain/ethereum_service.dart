import 'package:web3dart/web3dart.dart';
import 'package:http/http.dart' as http;

import '../../../core/constants/chain_config.dart';
import 'blockchain_service.dart';

/// Ethereum (and EVM-compatible) blockchain service using web3dart.
/// BSC and Polygon use the same implementation — just different RPC URLs.
class EthereumService implements BlockchainService {
  final Web3Client _client;
  final int _chainId;

  EthereumService({ChainId chain = ChainId.ethereum})
      : _chainId = chain.id,
        _client = Web3Client(
          ChainConfig.rpcUrls[chain]!,
          http.Client(),
        );

  @override
  Future<double> getBalance(String address) async {
    final ethAddress = EthereumAddress.fromHex(address);
    final balance = await _client.getBalance(ethAddress);
    // Convert from wei to ether
    return balance.getValueInUnit(EtherUnit.ether);
  }

  @override
  Future<double> estimateGas({
    required String fromAddress,
    required String toAddress,
    required BigInt amountWei,
  }) async {
    final gas = await _client.estimateGas(
      sender: EthereumAddress.fromHex(fromAddress),
      to: EthereumAddress.fromHex(toAddress),
      value: EtherAmount.inWei(amountWei),
    );
    final gasPrice = await _client.getGasPrice();
    final feeWei = gas * gasPrice.getInWei;
    return feeWei / BigInt.from(10).pow(18);
  }

  @override
  Future<String> sendTransaction({
    required String fromAddress,
    required String toAddress,
    required BigInt amountWei,
    required Future<String> Function() withKey,
  }) async {
    // Retrieve key only within this signing scope
    final rawKey = await withKey();
    try {
      final credentials = EthPrivateKey.fromHex(rawKey);
      final txHash = await _client.sendTransaction(
        credentials,
        Transaction(
          from: EthereumAddress.fromHex(fromAddress),
          to: EthereumAddress.fromHex(toAddress),
          value: EtherAmount.inWei(amountWei),
        ),
        chainId: _chainId,
      );
      return txHash;
    } finally {
      // rawKey goes out of scope here; Dart GC handles cleanup
    }
  }

  /// Returns the nonce for [address] (next transaction count).
  Future<int> getNonce(String address) =>
      _client.getTransactionCount(EthereumAddress.fromHex(address));

  void dispose() => _client.dispose();
}
