import 'dart:convert';

import 'package:hive_flutter/hive_flutter.dart';

import '../../../core/constants/app_constants.dart';
import '../../models/transaction_model.dart';
import '../../models/wallet_model.dart';

/// Local persistence using Hive. Stores only non-sensitive data:
/// — wallet metadata (address, chain, name — NOT private key)
/// — transaction history cache
/// — app settings
///
/// Private keys and seed phrases live exclusively in [SecureStorageService].
///
/// Boxes are opened once and cached to avoid async overhead on every operation.
class HiveDatasource {
  // Lazily-initialised box cache — opened once, reused thereafter.
  Box? _settingsBox;
  Box? _txBox;

  Future<Box> _settings() async =>
      _settingsBox ??= await Hive.openBox(AppConstants.settingsBox);

  Future<Box> _tx() async =>
      _txBox ??= await Hive.openBox(AppConstants.transactionHistoryBox);

  // ── Wallet metadata ───────────────────────────────────────────────────────

  Future<void> saveWalletMetadata(WalletModel model) async {
    final box = await _settings();
    await box.put('wallet', jsonEncode(model.toJson()));
  }

  Future<WalletModel?> getWalletMetadata() async {
    final box = await _settings();
    final raw = box.get('wallet') as String?;
    if (raw == null) return null;
    return WalletModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<void> deleteWalletMetadata() async {
    final box = await _settings();
    await box.delete('wallet');
  }

  // ── Transaction history ───────────────────────────────────────────────────

  Future<void> saveTransaction(TransactionModel model) async {
    final box = await _tx();
    await box.put(model.hash, jsonEncode(model.toJson()));
  }

  Future<List<TransactionModel>> getTransactions({
    int limit = 20,
    int offset = 0,
  }) async {
    final box = await _tx();
    final all =
        box.values
            .map(
              (v) => TransactionModel.fromJson(
                jsonDecode(v as String) as Map<String, dynamic>,
              ),
            )
            .toList()
          ..sort((a, b) => b.timestampMs.compareTo(a.timestampMs));
    return all.skip(offset).take(limit).toList();
  }

  // ── Settings ──────────────────────────────────────────────────────────────

  Future<void> saveSetting(String key, dynamic value) async {
    final box = await _settings();
    await box.put(key, value);
  }

  Future<T?> getSetting<T>(String key) async {
    final box = await _settings();
    return box.get(key) as T?;
  }

  // ── Favorite tokens ───────────────────────────────────────────────────────

  static const _favoritesKey = 'favorite_token_ids';

  Future<void> saveFavoriteTokenIds(Set<String> ids) async {
    final box = await _settings();
    await box.put(_favoritesKey, ids.toList());
  }

  Future<Set<String>> getFavoriteTokenIds() async {
    final box = await _settings();
    final raw = box.get(_favoritesKey);
    if (raw == null) return {};
    return List<String>.from(raw as List).toSet();
  }
}
