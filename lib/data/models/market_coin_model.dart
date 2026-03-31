import '../../core/constants/app_constants.dart';
import '../../domain/entities/market_coin.dart';

/// Maps the Binance `/ticker/24hr` JSON response to [MarketCoin].
class MarketCoinModel {
  final String id;
  final String symbol;
  final String name;
  final String image;
  final double currentPrice;
  final double marketCap;
  final int marketCapRank;
  final double priceChange24h;
  final double priceChangePercent24h;
  final double totalVolume;
  final List<double> sparkline;

  const MarketCoinModel({
    required this.id,
    required this.symbol,
    required this.name,
    required this.image,
    required this.currentPrice,
    required this.marketCap,
    required this.marketCapRank,
    required this.priceChange24h,
    required this.priceChangePercent24h,
    required this.totalVolume,
    required this.sparkline,
  });

  /// Parses a Binance 24hr ticker response.
  /// [coinId] and [name] are provided externally since Binance only returns
  /// the trading pair symbol, not display metadata.
  factory MarketCoinModel.fromBinanceTicker(
    Map<String, dynamic> json, {
    required String coinId,
    required String name,
  }) {
    return MarketCoinModel(
      id: coinId,
      symbol: AppConstants.coinSymbols[coinId] ?? coinId.toUpperCase(),
      name: name,
      image: AppConstants.coinImageUrls[coinId] ?? '',
      currentPrice: double.tryParse(json['lastPrice'] as String? ?? '0') ?? 0,
      marketCap: 0,
      marketCapRank: 0,
      priceChange24h:
          double.tryParse(json['priceChange'] as String? ?? '0') ?? 0,
      priceChangePercent24h:
          double.tryParse(json['priceChangePercent'] as String? ?? '0') ?? 0,
      totalVolume: double.tryParse(json['quoteVolume'] as String? ?? '0') ?? 0,
      sparkline: const [],
    );
  }

  MarketCoin toEntity() => MarketCoin(
    id: id,
    symbol: symbol,
    name: name,
    imageUrl: image,
    currentPrice: currentPrice,
    marketCap: marketCap,
    marketCapRank: marketCapRank,
    priceChange24h: priceChange24h,
    priceChangePercent24h: priceChangePercent24h,
    volume24h: totalVolume,
    sparkline7d: sparkline,
  );
}
