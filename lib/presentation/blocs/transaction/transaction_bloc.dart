import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/usecases/transaction/get_transaction_history_usecase.dart';
import '../../../domain/usecases/transaction/send_transaction_usecase.dart';
import '../../../domain/repositories/transaction_repository.dart';
import 'transaction_event.dart';
import 'transaction_state.dart';

const _kPageSize = 20;

class TransactionBloc extends Bloc<TransactionEvent, TransactionState> {
  final GetTransactionHistoryUseCase _getHistory;
  final SendTransactionUseCase _sendTransaction;
  final TransactionRepository _transactionRepository;

  TransactionBloc({
    required GetTransactionHistoryUseCase getHistory,
    required SendTransactionUseCase sendTransaction,
    required TransactionRepository transactionRepository,
  }) : _getHistory = getHistory,
       _sendTransaction = sendTransaction,
       _transactionRepository = transactionRepository,
       super(const TransactionInitial()) {
    on<TransactionHistoryLoadRequested>(_onLoadHistory);
    on<TransactionHistoryLoadMoreRequested>(
      _onLoadMore,
      transformer: droppable(),
    );
    on<TransactionSendRequested>(_onSend);
    on<TransactionFeeEstimateRequested>(_onEstimateFee);
  }

  Future<void> _onLoadHistory(
    TransactionHistoryLoadRequested event,
    Emitter<TransactionState> emit,
  ) async {
    emit(const TransactionLoading());
    try {
      final transactions = await _getHistory(limit: _kPageSize, offset: 0);
      emit(
        TransactionHistoryLoaded(
          transactions,
          hasMore: transactions.length == _kPageSize,
        ),
      );
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onLoadMore(
    TransactionHistoryLoadMoreRequested event,
    Emitter<TransactionState> emit,
  ) async {
    final current = state;
    if (current is! TransactionHistoryLoaded) return;
    if (!current.hasMore || current.isLoadingMore) return;

    emit(current.copyWith(isLoadingMore: true));
    try {
      final next = await _getHistory(
        limit: _kPageSize,
        offset: current.transactions.length,
      );
      emit(
        current.copyWith(
          transactions: [...current.transactions, ...next],
          hasMore: next.length == _kPageSize,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      emit(current.copyWith(isLoadingMore: false));
    }
  }

  Future<void> _onSend(
    TransactionSendRequested event,
    Emitter<TransactionState> emit,
  ) async {
    emit(const TransactionLoading());
    try {
      final tx = await _sendTransaction(
        SendTransactionParams(
          toAddress: event.toAddress,
          amount: event.amount,
          tokenSymbol: event.tokenSymbol,
        ),
      );
      emit(TransactionSuccess(tx));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }

  Future<void> _onEstimateFee(
    TransactionFeeEstimateRequested event,
    Emitter<TransactionState> emit,
  ) async {
    try {
      final fee = await _transactionRepository.estimateFee(
        toAddress: event.toAddress,
        amount: event.amount,
        tokenSymbol: event.tokenSymbol,
      );
      emit(TransactionFeeEstimated(fee));
    } catch (e) {
      emit(TransactionError(e.toString()));
    }
  }
}
