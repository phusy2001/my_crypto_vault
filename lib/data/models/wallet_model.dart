import '../../core/constants/chain_config.dart';
import '../../domain/entities/wallet.dart';

/// Data model for [Wallet]. Handles JSON serialisation for Hive.
class WalletModel {
  final String address;
  final int chainId;
  final String name;
  final int createdAtMs; // stored as ms since epoch

  const WalletModel({
    required this.address,
    required this.chainId,
    required this.name,
    required this.createdAtMs,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) => WalletModel(
        address: json['address'] as String,
        chainId: json['chainId'] as int,
        name: json['name'] as String,
        createdAtMs: json['createdAtMs'] as int,
      );

  Map<String, dynamic> toJson() => {
        'address': address,
        'chainId': chainId,
        'name': name,
        'createdAtMs': createdAtMs,
      };

  factory WalletModel.fromEntity(Wallet wallet) => WalletModel(
        address: wallet.address,
        chainId: wallet.chain.id,
        name: wallet.name,
        createdAtMs: wallet.createdAt.millisecondsSinceEpoch,
      );

  Wallet toEntity() {
    final chain = ChainId.values.firstWhere(
      (c) => c.id == chainId,
      orElse: () => ChainId.ethereum,
    );
    return Wallet(
      address: address,
      chain: chain,
      name: name,
      createdAt: DateTime.fromMillisecondsSinceEpoch(createdAtMs),
    );
  }
}
