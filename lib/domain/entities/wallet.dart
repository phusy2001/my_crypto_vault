import 'package:equatable/equatable.dart';

import '../../core/constants/chain_config.dart';

/// Pure domain entity — no Flutter, no packages, no JSON.
/// Only carries data that matters to business logic.
class Wallet extends Equatable {
  final String address;
  final ChainId chain;
  final String name;
  final DateTime createdAt;

  const Wallet({
    required this.address,
    required this.chain,
    required this.name,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [address, chain, name, createdAt];
}
