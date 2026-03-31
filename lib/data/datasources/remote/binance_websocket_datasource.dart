import 'dart:async';
import 'dart:convert';

import 'package:logger/logger.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../core/constants/app_constants.dart';
import '../../models/binance_ticker_model.dart';

/// Connects to the Binance combined miniTicker WebSocket stream and emits
/// a map of { SYMBOL → [BinanceTickerModel] } on every tick received.
///
/// Handles reconnection automatically with exponential back-off (max 32 s).
///
/// Binance endpoint:
///   wss://stream.binance.com:9443/stream?streams=btcusdt@miniTicker/ethusdt@miniTicker/...
class BinanceWebSocketDatasource {
  static final _log = Logger();

  /// Symbols to subscribe to (lowercase required by Binance).
  static final List<String> _streams =
      AppConstants.binanceSymbolToId.keys
          .map((s) => '${s.toLowerCase()}@miniTicker')
          .toList();

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  Timer? _reconnectTimer;
  int _reconnectDelay = 1; // seconds, doubles on each failure (max 32)

  /// True while the caller wants the connection to stay alive.
  /// Set by [connect], cleared by [disconnect].
  bool _active = false;

  /// True only after [dispose] is called (StreamController permanently closed).
  bool _disposed = false;

  final StreamController<Map<String, BinanceTickerModel>> _controller =
      StreamController.broadcast();

  /// Subscribe to this stream for live ticker updates.
  Stream<Map<String, BinanceTickerModel>> get tickerStream =>
      _controller.stream;

  /// Opens (or re-opens) the WebSocket connection and starts emitting data.
  /// Safe to call multiple times — cancels any existing connection first.
  void connect() {
    if (_disposed) return;
    _active = true;
    _reconnectDelay = 1;
    _cancel(); // tear down any previous connection cleanly
    _openConnection();
  }

  /// Stops the WebSocket connection. Does NOT permanently close the stream,
  /// so [connect] can reopen it later (e.g. on app resume).
  void disconnect() {
    _active = false;
    _reconnectTimer?.cancel();
    _reconnectTimer = null;
    _cancel();
  }

  /// Permanently shuts down this datasource. Call only when the object is
  /// being garbage-collected (i.e. the DI container is torn down).
  void dispose() {
    _disposed = true;
    disconnect();
    _controller.close();
  }

  // ── Private helpers ───────────────────────────────────────────────────────

  /// Cancels the current channel and subscription without touching [_active].
  void _cancel() {
    _sub?.cancel();
    _sub = null;
    _channel?.sink.close();
    _channel = null;
  }

  void _openConnection() {
    if (_disposed || !_active) return;

    final streamParam = _streams.join('/');
    final uri = Uri.parse(
      '${AppConstants.binanceWsBaseUrl}?streams=$streamParam',
    );

    try {
      _channel = WebSocketChannel.connect(uri);
      _reconnectDelay = 1; // reset back-off on successful connect

      _sub = _channel!.stream.listen(
        _onMessage,
        onError: _onError,
        onDone: _onDone,
        cancelOnError: false,
      );

      _log.d('Binance WS connected: $uri');
    } catch (e) {
      _log.e('Binance WS connect failed: $e');
      _scheduleReconnect();
    }
  }

  void _onMessage(dynamic raw) {
    if (_disposed) return;
    try {
      final json = jsonDecode(raw as String) as Map<String, dynamic>;

      // Combined-stream envelope: { "stream": "...", "data": { ... } }
      final data = json['data'];
      if (data == null) return;

      final ticker = BinanceTickerModel.fromJson(data as Map<String, dynamic>);
      _controller.add({ticker.symbol: ticker});
    } catch (e) {
      _log.w('Binance WS parse error: $e');
    }
  }

  void _onError(Object error) {
    _log.e('Binance WS error: $error');
    _scheduleReconnect();
  }

  void _onDone() {
    if (_disposed || !_active) return;
    _log.w('Binance WS closed — reconnecting in ${_reconnectDelay}s');
    _scheduleReconnect();
  }

  void _scheduleReconnect() {
    if (_disposed || !_active) return;
    _cancel();

    _reconnectTimer = Timer(Duration(seconds: _reconnectDelay), () {
      _reconnectDelay = (_reconnectDelay * 2).clamp(1, 32);
      _openConnection();
    });
  }
}
