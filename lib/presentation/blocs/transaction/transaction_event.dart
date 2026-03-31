import 'package:equatable/equatable.dart';

abstract class TransactionEvent extends Equatable {
  const TransactionEvent();
  @override
  List<Object?> get props => [];
}

class TransactionHistoryLoadRequested extends TransactionEvent {
  const TransactionHistoryLoadRequested();
}

class TransactionHistoryLoadMoreRequested extends TransactionEvent {
  const TransactionHistoryLoadMoreRequested();
}

class TransactionSendRequested extends TransactionEvent {
  final String toAddress;
  final double amount;
  final String tokenSymbol;

  const TransactionSendRequested({
    required this.toAddress,
    required this.amount,
    required this.tokenSymbol,
  });

  @override
  List<Object?> get props => [toAddress, amount, tokenSymbol];
}

class TransactionFeeEstimateRequested extends TransactionEvent {
  final String toAddress;
  final double amount;
  final String tokenSymbol;

  const TransactionFeeEstimateRequested({
    required this.toAddress,
    required this.amount,
    required this.tokenSymbol,
  });

  @override
  List<Object?> get props => [toAddress, amount, tokenSymbol];
}
