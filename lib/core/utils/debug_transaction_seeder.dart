import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../data/models/transaction_model.dart';
import '../constants/app_constants.dart';

/// Seeds fake transactions for UI/pagination testing.
/// Only runs in debug mode and only if the box is empty.
///
/// Target address: 0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045 (Vitalik — public test address)
Future<void> seedDebugTransactions({String? myAddress}) async {
  if (!kDebugMode) return;

  final box = await Hive.openBox(AppConstants.transactionHistoryBox);
  if (box.isNotEmpty) return; // already seeded — don't duplicate

  const vitalik = '0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045';
  final wallet = myAddress ?? '0x0000000000000000000000000000000000000001';

  final now = DateTime.now();

  final seeds = <TransactionModel>[
    // ── Receives ────────────────────────────────────────────────────────────
    TransactionModel(
      hash: '0xabc001',
      fromAddress: vitalik,
      toAddress: wallet,
      amount: 1.5,
      symbol: 'ETH',
      feeEth: 0.0012,
      status: 'confirmed',
      type: 'receive',
      timestampMs:
          now.subtract(const Duration(minutes: 5)).millisecondsSinceEpoch,
      blockNumber: 21900010,
    ),
    TransactionModel(
      hash: '0xabc002',
      fromAddress: vitalik,
      toAddress: wallet,
      amount: 200.0,
      symbol: 'USDC',
      feeEth: 0.0009,
      status: 'confirmed',
      type: 'receive',
      timestampMs:
          now.subtract(const Duration(hours: 2)).millisecondsSinceEpoch,
      blockNumber: 21899800,
    ),
    TransactionModel(
      hash: '0xabc003',
      fromAddress: vitalik,
      toAddress: wallet,
      amount: 0.05,
      symbol: 'BTC',
      feeEth: 0.0005,
      status: 'pending',
      type: 'receive',
      timestampMs:
          now.subtract(const Duration(hours: 6)).millisecondsSinceEpoch,
    ),
    // ── Sends ───────────────────────────────────────────────────────────────
    TransactionModel(
      hash: '0xabc004',
      fromAddress: wallet,
      toAddress: vitalik,
      amount: 0.25,
      symbol: 'ETH',
      feeEth: 0.0021,
      status: 'confirmed',
      type: 'send',
      timestampMs: now.subtract(const Duration(days: 1)).millisecondsSinceEpoch,
      blockNumber: 21895000,
    ),
    TransactionModel(
      hash: '0xabc005',
      fromAddress: wallet,
      toAddress: vitalik,
      amount: 50.0,
      symbol: 'USDC',
      feeEth: 0.0008,
      status: 'failed',
      type: 'send',
      timestampMs: now.subtract(const Duration(days: 2)).millisecondsSinceEpoch,
      blockNumber: 21880000,
    ),
    TransactionModel(
      hash: '0xabc006',
      fromAddress: wallet,
      toAddress: vitalik,
      amount: 100.0,
      symbol: 'MATIC',
      feeEth: 0.0003,
      status: 'confirmed',
      type: 'send',
      timestampMs: now.subtract(const Duration(days: 3)).millisecondsSinceEpoch,
      blockNumber: 21870000,
    ),
    // ── Extra rows to test infinite scroll pagination ────────────────────────
    ...List.generate(30, (i) {
      final isSend = i.isEven;
      return TransactionModel(
        hash: '0xpage${i.toString().padLeft(3, '0')}',
        fromAddress: isSend ? wallet : vitalik,
        toAddress: isSend ? vitalik : wallet,
        amount: (i + 1) * 0.01,
        symbol: ['ETH', 'BTC', 'BNB', 'USDC'][i % 4],
        feeEth: 0.0005,
        status: 'confirmed',
        type: isSend ? 'send' : 'receive',
        timestampMs: now.subtract(Duration(days: 4 + i)).millisecondsSinceEpoch,
        blockNumber: 21860000 - i * 100,
      );
    }),
  ];

  for (final tx in seeds) {
    await box.put(tx.hash, jsonEncode(tx.toJson()));
  }

  debugPrint('[Seeder] Inserted ${seeds.length} test transactions.');
}
