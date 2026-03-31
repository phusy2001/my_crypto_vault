import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/app_constants.dart';
import '../../../domain/entities/market_coin.dart';
import '../../../domain/usecases/market/get_market_prices_usecase.dart';
import '../../../domain/repositories/market_repository.dart';
import 'market_event.dart';
import 'market_state.dart';

class MarketBloc extends Bloc<MarketEvent, MarketState> {
  final GetMarketPricesUseCase _getMarketPrices;
  final MarketRepository _marketRepository;

  StreamSubscription<Map<String, MarketCoin>>? _wsSub;

  MarketBloc({
    required GetMarketPricesUseCase getMarketPrices,
    required MarketRepository marketRepository,
  }) : _getMarketPrices = getMarketPrices,
       _marketRepository = marketRepository,
       super(const MarketInitial()) {
    on<MarketLoadRequested>(_onLoad);
    on<MarketTickerStarted>(_onTickerStarted);
    on<MarketTickerStopped>(_onTickerStopped);
    on<MarketTickerPatched>(_onTickerPatched);
    on<MarketCoinDetailRequested>(_onCoinDetail);
  }

  // ── Initial / manual load ────────────────────────────────────────────────

  Future<void> _onLoad(
    MarketLoadRequested event,
    Emitter<MarketState> emit,
  ) async {
    final current = state;
    if (current is MarketLoaded) {
      emit(current.copyWith(isRefreshing: true));
    } else {
      emit(const MarketLoading());
    }

    try {
      final coins = await _getMarketPrices(limit: 10);
      emit(MarketLoaded(coins, lastUpdated: DateTime.now()));
    } catch (e) {
      final prev =
          state is MarketLoaded
              ? (state as MarketLoaded).coins
              : const <MarketCoin>[];
      emit(MarketError(e.toString(), previousCoins: prev));
    }
  }

  // ── WebSocket ticker ─────────────────────────────────────────────────────

  Future<void> _onTickerStarted(
    MarketTickerStarted event,
    Emitter<MarketState> emit,
  ) async {
    // Cancel any existing subscription before opening a new one
    await _wsSub?.cancel();

    _marketRepository.startStream();

    _wsSub = _marketRepository.watchPrices().listen(
      (ticks) => add(MarketTickerPatched(ticks)),
      onError: (_) {
        // WS datasource handles reconnection internally; ignore stream errors here
      },
    );
  }

  Future<void> _onTickerStopped(
    MarketTickerStopped event,
    Emitter<MarketState> emit,
  ) async {
    await _wsSub?.cancel();
    _wsSub = null;
    _marketRepository.stopStream();
  }

  /// Merge incoming Binance WS tick patches onto the existing REST coin list.
  /// Only price / change / volume are overwritten; name, rank, etc.
  /// are preserved from the original REST snapshot.
  Future<void> _onTickerPatched(
    MarketTickerPatched event,
    Emitter<MarketState> emit,
  ) async {
    final current = state;
    if (current is! MarketLoaded) return;

    // Build a reverse lookup: coinId → Binance symbol
    final idToSymbol = {
      for (final e in AppConstants.binanceSymbolToId.entries) e.value: e.key,
    };

    final updated =
        current.coins.map((coin) {
          final symbol = idToSymbol[coin.id];
          if (symbol == null) return coin;
          final tick = event.ticks[symbol];
          if (tick == null) return coin;
          return coin.copyWithTick(
            currentPrice: tick.currentPrice,
            priceChange24h: tick.priceChange24h,
            priceChangePercent24h: tick.priceChangePercent24h,
            volume24h: tick.volume24h,
          );
        }).toList();

    emit(current.copyWith(coins: updated, lastUpdated: DateTime.now()));
  }

  // ── Coin detail ──────────────────────────────────────────────────────────

  Future<void> _onCoinDetail(
    MarketCoinDetailRequested event,
    Emitter<MarketState> emit,
  ) async {
    // Reuse the coin already in state — avoid an extra REST call.
    final current = state;
    MarketCoin? coin;
    if (current is MarketLoaded) {
      coin = current.coins.where((c) => c.id == event.coinId).firstOrNull;
    } else if (current is MarketCoinDetailLoaded &&
        current.coin.id == event.coinId) {
      coin = current.coin;
    }

    emit(const MarketLoading());
    try {
      // Fetch coin snapshot only if not already in state
      coin ??= (await _getMarketPrices(
        limit: 100,
      )).firstWhere((c) => c.id == event.coinId);

      // History is cached in the datasource for 5 min — safe to call on every period switch
      final history = await _marketRepository.getPriceHistory(
        coinId: event.coinId,
        days: event.days,
      );
      emit(
        MarketCoinDetailLoaded(
          coin: coin,
          priceHistory: history,
          days: event.days,
        ),
      );
    } catch (e) {
      emit(MarketError(e.toString()));
    }
  }

  @override
  Future<void> close() async {
    await _wsSub?.cancel();
    _marketRepository.stopStream();
    return super.close();
  }
}
