import 'package:equatable/equatable.dart';

import '../../../domain/entities/market_coin.dart';

abstract class MarketEvent extends Equatable {
  const MarketEvent();
  @override
  List<Object?> get props => [];
}

/// Initial load or manual pull-to-refresh (shows loading spinner).
class MarketLoadRequested extends MarketEvent {
  const MarketLoadRequested();
}

/// Start Binance WebSocket stream + optional fallback polling.
class MarketTickerStarted extends MarketEvent {
  const MarketTickerStarted();
}

/// Stop Binance WebSocket stream.
class MarketTickerStopped extends MarketEvent {
  const MarketTickerStopped();
}

/// Internal — emitted by the WS stream subscription when a tick arrives.
/// Carries partial [MarketCoin] data (price, change, volume) to merge onto
/// the existing REST snapshot in state.
class MarketTickerPatched extends MarketEvent {
  /// key = Binance symbol (e.g. "BTCUSDT"), value = tick patch
  final Map<String, MarketCoin> ticks;
  const MarketTickerPatched(this.ticks);
  @override
  List<Object?> get props => [ticks];
}

class MarketCoinDetailRequested extends MarketEvent {
  final String coinId;
  final int days;
  const MarketCoinDetailRequested({required this.coinId, this.days = 7});
  @override
  List<Object?> get props => [coinId, days];
}
