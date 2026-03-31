import 'package:equatable/equatable.dart';

enum TransactionStatus { pending, confirmed, failed }
enum TransactionType { send, receive }

class Transaction extends Equatable {
  final String hash;
  final String fromAddress;
  final String toAddress;
  final double amount;
  final String symbol;
  final double feeEth;
  final TransactionStatus status;
  final TransactionType type;
  final DateTime timestamp;
  final int? blockNumber;

  const Transaction({
    required this.hash,
    required this.fromAddress,
    required this.toAddress,
    required this.amount,
    required this.symbol,
    required this.feeEth,
    required this.status,
    required this.type,
    required this.timestamp,
    this.blockNumber,
  });

  bool get isIncoming => type == TransactionType.receive;

  @override
  List<Object?> get props => [hash, fromAddress, toAddress, amount, status];
}
