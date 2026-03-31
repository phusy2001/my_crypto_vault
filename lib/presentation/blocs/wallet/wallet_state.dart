import 'package:equatable/equatable.dart';

import '../../../domain/entities/wallet.dart';
import '../../../domain/entities/token.dart';

abstract class WalletState extends Equatable {
  const WalletState();
  @override
  List<Object?> get props => [];
}

class WalletInitial extends WalletState {
  const WalletInitial();
}

class WalletLoading extends WalletState {
  const WalletLoading();
}

/// Wallet exists and is fully loaded with token balances.
class WalletLoaded extends WalletState {
  final Wallet wallet;
  final List<Token> tokens;
  final double totalBalanceUsd;

  const WalletLoaded({
    required this.wallet,
    required this.tokens,
    required this.totalBalanceUsd,
  });

  @override
  List<Object?> get props => [wallet, tokens, totalBalanceUsd];
}

/// No wallet has been created or imported yet.
class WalletNotFound extends WalletState {
  const WalletNotFound();
}

class WalletError extends WalletState {
  final String message;
  const WalletError(this.message);
  @override
  List<Object?> get props => [message];
}
