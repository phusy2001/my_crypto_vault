import 'package:equatable/equatable.dart';

/// Market data for a single coin.
class MarketCoin extends Equatable {
  final String id;
  final String symbol;
  final String name;
  final String imageUrl;
  final double currentPrice;
  final double marketCap;
  final int marketCapRank;
  final double priceChange24h;
  final double priceChangePercent24h;
  final double volume24h;
  final List<double> sparkline7d; // price points for mini-chart

  const MarketCoin({
    required this.id,
    required this.symbol,
    required this.name,
    required this.imageUrl,
    required this.currentPrice,
    required this.marketCap,
    required this.marketCapRank,
    required this.priceChange24h,
    required this.priceChangePercent24h,
    required this.volume24h,
    this.sparkline7d = const [],
  });

  bool get isPositive => priceChangePercent24h >= 0;

  /// Patches only the fields that Binance miniTicker provides.
  /// Static fields (name, image, marketCap, rank, sparkline) are preserved.
  MarketCoin copyWithTick({
    double? currentPrice,
    double? priceChange24h,
    double? priceChangePercent24h,
    double? volume24h,
  }) => MarketCoin(
    id: id,
    symbol: symbol,
    name: name,
    imageUrl: imageUrl,
    currentPrice: currentPrice ?? this.currentPrice,
    marketCap: marketCap,
    marketCapRank: marketCapRank,
    priceChange24h: priceChange24h ?? this.priceChange24h,
    priceChangePercent24h: priceChangePercent24h ?? this.priceChangePercent24h,
    volume24h: volume24h ?? this.volume24h,
    sparkline7d: sparkline7d,
  );

  @override
  List<Object?> get props => [id, currentPrice, priceChangePercent24h];
}
