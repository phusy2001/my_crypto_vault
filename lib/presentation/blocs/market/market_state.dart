import 'package:equatable/equatable.dart';

import '../../../domain/entities/market_coin.dart';

abstract class MarketState extends Equatable {
  const MarketState();
  @override
  List<Object?> get props => [];
}

class MarketInitial extends MarketState {
  const MarketInitial();
}

class MarketLoading extends MarketState {
  const MarketLoading();
}

class MarketLoaded extends MarketState {
  final List<MarketCoin> coins;
  final DateTime lastUpdated;

  /// True during a silent background refresh — UI should NOT show a full
  /// loading spinner, only a subtle indicator (e.g. a dot or timestamp).
  final bool isRefreshing;

  const MarketLoaded(
    this.coins, {
    required this.lastUpdated,
    this.isRefreshing = false,
  });

  MarketLoaded copyWith({
    List<MarketCoin>? coins,
    DateTime? lastUpdated,
    bool? isRefreshing,
  }) =>
      MarketLoaded(
        coins ?? this.coins,
        lastUpdated: lastUpdated ?? this.lastUpdated,
        isRefreshing: isRefreshing ?? this.isRefreshing,
      );

  @override
  List<Object?> get props => [coins, lastUpdated, isRefreshing];
}

class MarketCoinDetailLoaded extends MarketState {
  final MarketCoin coin;
  final List<List<double>> priceHistory;
  final int days;
  const MarketCoinDetailLoaded({
    required this.coin,
    required this.priceHistory,
    required this.days,
  });
  @override
  List<Object?> get props => [coin, priceHistory, days];
}

class MarketError extends MarketState {
  final String message;
  /// Keep the previous data visible while showing the error.
  final List<MarketCoin> previousCoins;
  const MarketError(this.message, {this.previousCoins = const []});
  @override
  List<Object?> get props => [message];
}
