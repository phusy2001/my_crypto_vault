import '../../core/constants/app_constants.dart';
import '../../domain/entities/market_coin.dart';
import '../../domain/repositories/market_repository.dart';
import '../datasources/remote/binance_websocket_datasource.dart';
import '../datasources/remote/market_remote_datasource.dart';
import '../models/binance_ticker_model.dart';

class MarketRepositoryImpl implements MarketRepository {
  final MarketRemoteDatasource _remoteDatasource;
  final BinanceWebSocketDatasource _wsDatasource;

  MarketRepositoryImpl({
    required MarketRemoteDatasource remoteDatasource,
    required BinanceWebSocketDatasource wsDatasource,
  }) : _remoteDatasource = remoteDatasource,
       _wsDatasource = wsDatasource;

  // ── Binance REST ──────────────────────────────────────────────────────────

  @override
  Future<List<MarketCoin>> getTopCoins({int limit = 10}) async {
    final models = await _remoteDatasource.getTopCoins(limit: limit);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<List<List<double>>> getPriceHistory({
    required String coinId,
    required int days,
  }) => _remoteDatasource.getPriceHistory(coinId: coinId, days: days);

  @override
  Future<Map<String, double>> getPrices({required List<String> coinIds}) =>
      _remoteDatasource.getPrices(coinIds: coinIds);

  // ── Binance WebSocket ─────────────────────────────────────────────────────

  @override
  Stream<Map<String, MarketCoin>> watchPrices() {
    // Transform each raw tick map into a { SYMBOL → MarketCoin } patch map.
    // The Bloc merges these patches onto the full REST coin list.
    return _wsDatasource.tickerStream.map(_tickerMapToCoinMap);
  }

  @override
  void startStream() => _wsDatasource.connect();

  @override
  void stopStream() => _wsDatasource.disconnect();

  // ── Private ───────────────────────────────────────────────────────────────

  Map<String, MarketCoin> _tickerMapToCoinMap(
    Map<String, BinanceTickerModel> tickers,
  ) {
    final result = <String, MarketCoin>{};
    for (final entry in tickers.entries) {
      final symbol = entry.key; // e.g. "BTCUSDT"
      final tick = entry.value;
      final coinId = AppConstants.binanceSymbolToId[symbol];
      if (coinId == null) continue;

      // Build a minimal MarketCoin carrying only the real-time fields.
      // The Bloc merges this with the full REST data via copyWithTick().
      result[symbol] = MarketCoin(
        id: coinId,
        symbol: AppConstants.coinSymbols[coinId] ?? coinId.toUpperCase(),
        name: '', // filled in from existing state
        imageUrl: '', // filled in from existing state
        currentPrice: tick.closePrice,
        marketCap: 0, // not in miniTicker
        marketCapRank: 0, // not in miniTicker
        priceChange24h: tick.priceChange24h,
        priceChangePercent24h: tick.priceChangePercent24h,
        volume24h: tick.quoteVolume,
      );
    }
    return result;
  }
}
