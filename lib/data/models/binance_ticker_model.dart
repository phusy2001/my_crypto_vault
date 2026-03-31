/// Parsed payload from Binance `<symbol>@miniTicker` stream.
///
/// Binance miniTicker JSON shape (inside the combined-stream "data" key):
/// {
///   "e": "24hrMiniTicker",
///   "E": 1672515782136,   // event time (ms)
///   "s": "BTCUSDT",       // symbol
///   "c": "16850.00",      // close price (= current price)
///   "o": "16500.00",      // open price (24h ago)
///   "h": "17000.00",      // 24h high
///   "l": "16400.00",      // 24h low
///   "v": "12345.678",     // base asset volume
///   "q": "207654321.00"   // quote asset volume (USD)
/// }
class BinanceTickerModel {
  final String symbol;        // e.g. "BTCUSDT"
  final double closePrice;    // current / last price
  final double openPrice;     // 24h open
  final double highPrice;     // 24h high
  final double lowPrice;      // 24h low
  final double volume;        // base volume
  final double quoteVolume;   // USD volume
  final DateTime eventTime;

  const BinanceTickerModel({
    required this.symbol,
    required this.closePrice,
    required this.openPrice,
    required this.highPrice,
    required this.lowPrice,
    required this.volume,
    required this.quoteVolume,
    required this.eventTime,
  });

  factory BinanceTickerModel.fromJson(Map<String, dynamic> json) {
    return BinanceTickerModel(
      symbol:      json['s'] as String,
      closePrice:  double.tryParse(json['c'] as String? ?? '0') ?? 0,
      openPrice:   double.tryParse(json['o'] as String? ?? '0') ?? 0,
      highPrice:   double.tryParse(json['h'] as String? ?? '0') ?? 0,
      lowPrice:    double.tryParse(json['l'] as String? ?? '0') ?? 0,
      volume:      double.tryParse(json['v'] as String? ?? '0') ?? 0,
      quoteVolume: double.tryParse(json['q'] as String? ?? '0') ?? 0,
      eventTime:   DateTime.fromMillisecondsSinceEpoch(json['E'] as int),
    );
  }

  /// 24h absolute price change (close - open).
  double get priceChange24h => closePrice - openPrice;

  /// 24h % change.
  double get priceChangePercent24h =>
      openPrice == 0 ? 0 : ((closePrice - openPrice) / openPrice) * 100;
}
