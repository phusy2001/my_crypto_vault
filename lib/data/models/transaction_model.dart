import '../../domain/entities/transaction.dart';

class TransactionModel {
  final String hash;
  final String fromAddress;
  final String toAddress;
  final double amount;
  final String symbol;
  final double feeEth;
  final String status;
  final String type;
  final int timestampMs;
  final int? blockNumber;

  const TransactionModel({
    required this.hash,
    required this.fromAddress,
    required this.toAddress,
    required this.amount,
    required this.symbol,
    required this.feeEth,
    required this.status,
    required this.type,
    required this.timestampMs,
    this.blockNumber,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) =>
      TransactionModel(
        hash: json['hash'] as String,
        fromAddress: json['fromAddress'] as String,
        toAddress: json['toAddress'] as String,
        amount: (json['amount'] as num).toDouble(),
        symbol: json['symbol'] as String,
        feeEth: (json['feeEth'] as num).toDouble(),
        status: json['status'] as String,
        type: json['type'] as String,
        timestampMs: json['timestampMs'] as int,
        blockNumber: json['blockNumber'] as int?,
      );

  Map<String, dynamic> toJson() => {
        'hash': hash,
        'fromAddress': fromAddress,
        'toAddress': toAddress,
        'amount': amount,
        'symbol': symbol,
        'feeEth': feeEth,
        'status': status,
        'type': type,
        'timestampMs': timestampMs,
        'blockNumber': blockNumber,
      };

  factory TransactionModel.fromEntity(Transaction tx) => TransactionModel(
        hash: tx.hash,
        fromAddress: tx.fromAddress,
        toAddress: tx.toAddress,
        amount: tx.amount,
        symbol: tx.symbol,
        feeEth: tx.feeEth,
        status: tx.status.name,
        type: tx.type.name,
        timestampMs: tx.timestamp.millisecondsSinceEpoch,
        blockNumber: tx.blockNumber,
      );

  Transaction toEntity() => Transaction(
        hash: hash,
        fromAddress: fromAddress,
        toAddress: toAddress,
        amount: amount,
        symbol: symbol,
        feeEth: feeEth,
        status: TransactionStatus.values.byName(status),
        type: TransactionType.values.byName(type),
        timestamp: DateTime.fromMillisecondsSinceEpoch(timestampMs),
        blockNumber: blockNumber,
      );
}
