import '../entities/market_coin.dart';

abstract class MarketRepository {
  /// One-shot fetch of top [limit] coins from Binance REST API.
  /// Returns snapshot: name, price, 24h change, volume, etc.
  Future<List<MarketCoin>> getTopCoins({int limit = 10});

  /// Fetches OHLC price history for [coinId] over [days].
  Future<List<List<double>>> getPriceHistory({
    required String coinId,
    required int days,
  });

  /// Fetches price for a specific list of coin IDs.
  Future<Map<String, double>> getPrices({required List<String> coinIds});

  /// Real-time Binance WebSocket stream.
  /// Each event is a map of { BINANCE_SYMBOL → patched [MarketCoin] }
  /// containing only the fields the miniTicker provides (price, change, volume).
  /// Callers merge this onto their existing [MarketCoin] list using [MarketCoin.copyWithTick].
  Stream<Map<String, MarketCoin>> watchPrices();

  /// Opens the underlying WebSocket connection.
  void startStream();

  /// Closes the underlying WebSocket connection.
  void stopStream();
}
