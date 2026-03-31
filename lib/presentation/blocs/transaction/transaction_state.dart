import 'package:equatable/equatable.dart';

import '../../../domain/entities/transaction.dart';

abstract class TransactionState extends Equatable {
  const TransactionState();
  @override
  List<Object?> get props => [];
}

class TransactionInitial extends TransactionState {
  const TransactionInitial();
}

class TransactionLoading extends TransactionState {
  const TransactionLoading();
}

class TransactionHistoryLoaded extends TransactionState {
  final List<Transaction> transactions;
  final bool hasMore;
  final bool isLoadingMore;

  const TransactionHistoryLoaded(
    this.transactions, {
    this.hasMore = false,
    this.isLoadingMore = false,
  });

  TransactionHistoryLoaded copyWith({
    List<Transaction>? transactions,
    bool? hasMore,
    bool? isLoadingMore,
  }) {
    return TransactionHistoryLoaded(
      transactions ?? this.transactions,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [transactions, hasMore, isLoadingMore];
}

class TransactionFeeEstimated extends TransactionState {
  final double feeEth;
  const TransactionFeeEstimated(this.feeEth);
  @override
  List<Object?> get props => [feeEth];
}

class TransactionSuccess extends TransactionState {
  final Transaction transaction;
  const TransactionSuccess(this.transaction);
  @override
  List<Object?> get props => [transaction];
}

class TransactionError extends TransactionState {
  final String message;
  const TransactionError(this.message);
  @override
  List<Object?> get props => [message];
}
