import 'dart:async';
import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../core/constants/app_constants.dart';
import '../../models/market_coin_model.dart';

/// Fetches market data from the Binance public REST API.
///
/// Mitigations applied here:
///  • Price-history cache: (coinId, days) results cached for [_historyCacheTtl]
///  • 429 retry: up to [_maxRetries] attempts with exponential back-off
class MarketRemoteDatasource {
  final Dio _dio;

  /// In-memory price-history cache: key = "$coinId:$days"
  final Map<String, _CacheEntry<List<List<double>>>> _historyCache = {};
  static const int _maxRetries = 3;

  MarketRemoteDatasource(this._dio);

  // ── Public API ─────────────────────────────────────────────────────────────

  Future<List<MarketCoinModel>> getTopCoins({int limit = 10}) async {
    final symbols = AppConstants.binanceSymbolToId.keys.toList();
    final response = await _getWithRetry<List<dynamic>>(
      '/ticker/24hr',
      queryParameters: {'symbols': jsonEncode(symbols)},
    );

    final models =
        (response ?? []).map((json) {
          final data = json as Map<String, dynamic>;
          final symbol = data['symbol'] as String;
          final coinId = AppConstants.binanceSymbolToId[symbol] ?? '';
          final name = AppConstants.coinNames[coinId] ?? '';
          return MarketCoinModel.fromBinanceTicker(
            data,
            coinId: coinId,
            name: name,
          );
        }).toList();

    // Sort by quote volume descending (proxy for market relevance)
    models.sort((a, b) => b.totalVolume.compareTo(a.totalVolume));
    return models.take(limit).toList();
  }

  Future<List<List<double>>> getPriceHistory({
    required String coinId,
    required int days,
  }) async {
    final cacheKey = '$coinId:$days';
    final cached = _historyCache[cacheKey];

    // Return cached value if still fresh
    if (cached != null && !cached.isExpired) {
      return cached.value;
    }

    // Convert coinId to Binance symbol
    final symbol =
        AppConstants.binanceSymbolToId.entries
            .where((e) => e.value == coinId)
            .map((e) => e.key)
            .firstOrNull;
    if (symbol == null) return [];

    final interval = days <= 1 ? '1h' : '1d';
    final klineLimit = days <= 1 ? 24 : days;

    final response = await _getWithRetry<List<dynamic>>(
      '/klines',
      queryParameters: {
        'symbol': symbol,
        'interval': interval,
        'limit': klineLimit,
      },
    );

    // Each kline: [openTime, open, high, low, close, volume, closeTime, ...]
    final result =
        (response ?? []).map((kline) {
          final k = kline as List<dynamic>;
          return [
            (k[0] as num).toDouble(), // timestamp
            double.tryParse(k[4].toString()) ?? 0, // close price
          ];
        }).toList();

    // Cache the result
    _historyCache[cacheKey] = _CacheEntry(
      result,
      ttl: const Duration(minutes: 5),
    );
    return result;
  }

  Future<Map<String, double>> getPrices({required List<String> coinIds}) async {
    // Convert coin IDs to Binance symbols
    final idToSymbol = <String, String>{
      for (final e in AppConstants.binanceSymbolToId.entries) e.value: e.key,
    };
    final symbols =
        coinIds
            .map((id) => idToSymbol[id])
            .where((s) => s != null)
            .cast<String>()
            .toList();

    if (symbols.isEmpty) return {};

    final response = await _getWithRetry<List<dynamic>>(
      '/ticker/price',
      queryParameters: {'symbols': jsonEncode(symbols)},
    );

    final result = <String, double>{};
    for (final item in response ?? []) {
      final json = item as Map<String, dynamic>;
      final symbol = json['symbol'] as String;
      final coinId = AppConstants.binanceSymbolToId[symbol];
      if (coinId != null) {
        result[coinId] = double.tryParse(json['price'] as String? ?? '0') ?? 0;
      }
    }
    return result;
  }

  // ── Private: retry logic ───────────────────────────────────────────────────

  /// GET with exponential back-off retry on HTTP 429 / network errors.
  Future<T?> _getWithRetry<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    int attempt = 0;
    int delaySeconds = 2;

    while (true) {
      try {
        final response = await _dio.get<T>(
          path,
          queryParameters: queryParameters,
        );
        return response.data;
      } on DioException catch (e) {
        final status = e.response?.statusCode;
        final isRateLimit = status == 418 || status == 429;
        final isServerError = status != null && status >= 500;
        final shouldRetry = isRateLimit || isServerError;

        if (shouldRetry && attempt < _maxRetries) {
          attempt++;
          final retryAfter = _parseRetryAfter(e.response);
          final waitSeconds = retryAfter ?? delaySeconds;
          await Future<void>.delayed(Duration(seconds: waitSeconds));
          delaySeconds *= 2; // exponential back-off
          continue;
        }

        if (isRateLimit) {
          throw DioException(
            requestOptions: e.requestOptions,
            error: 'Binance rate limit reached. Please wait a moment.',
            type: DioExceptionType.badResponse,
            response: e.response,
          );
        }
        rethrow;
      }
    }
  }

  int? _parseRetryAfter(Response<dynamic>? response) {
    final header = response?.headers.value('retry-after');
    if (header == null) return null;
    return int.tryParse(header);
  }
}

// ── Cache helper ──────────────────────────────────────────────────────────────

class _CacheEntry<T> {
  final T value;
  final DateTime _createdAt;
  final Duration _ttl;

  _CacheEntry(this.value, {Duration ttl = const Duration(minutes: 5)})
    : _createdAt = DateTime.now(),
      _ttl = ttl;

  bool get isExpired => DateTime.now().difference(_createdAt) > _ttl;
}
