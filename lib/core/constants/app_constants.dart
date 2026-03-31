/// App-wide constants. No secrets here — only public config.
class AppConstants {
  AppConstants._();

  static const String appName = 'MyCryptoVault';

  // ── API ─────────────────────────────────────────────────────────────────
  static const String binanceRestBaseUrl = 'https://api.binance.com/api/v3';

  // ── Binance WebSocket ────────────────────────────────────────────────────
  /// Combined-stream endpoint — supports multiple streams in one connection.
  static const String binanceWsBaseUrl = 'wss://stream.binance.com:9443/stream';

  /// Binance symbol → internal coin ID mapping.
  /// Used to merge real-time WS ticks onto the REST snapshot data.
  static const Map<String, String> binanceSymbolToId = {
    'BTCUSDT': 'bitcoin',
    'ETHUSDT': 'ethereum',
    'BNBUSDT': 'binancecoin',
    'MATICUSDT': 'matic-network',
    'SOLUSDT': 'solana',
    'XRPUSDT': 'ripple',
    'ADAUSDT': 'cardano',
    'DOGEUSDT': 'dogecoin',
    'USDCUSDT': 'usd-coin',
    'LTCUSDT': 'litecoin',
  };
  static const Duration apiTimeout = Duration(seconds: 15);

  // ── Coin display metadata ───────────────────────────────────────────────
  static const Map<String, String> coinNames = {
    'bitcoin': 'Bitcoin',
    'ethereum': 'Ethereum',
    'binancecoin': 'BNB',
    'matic-network': 'Polygon',
    'solana': 'Solana',
    'ripple': 'XRP',
    'cardano': 'Cardano',
    'dogecoin': 'Dogecoin',
    'usd-coin': 'USD Coin',
    'litecoin': 'Litecoin',
  };

  /// Coin ID → ticker symbol used throughout the UI.
  static const Map<String, String> coinSymbols = {
    'bitcoin': 'BTC',
    'ethereum': 'ETH',
    'binancecoin': 'BNB',
    'matic-network': 'MATIC',
    'solana': 'SOL',
    'ripple': 'XRP',
    'cardano': 'ADA',
    'dogecoin': 'DOGE',
    'usd-coin': 'USDC',
    'litecoin': 'LTC',
  };

  /// Coin ID → remote icon URL (32px PNG from the cryptocurrency-icons CDN).
  /// Falls back gracefully to a letter avatar in the UI when unavailable.
  static const String _iconBase =
      'https://raw.githubusercontent.com/spothq/cryptocurrency-icons/master/32/color';

  static const Map<String, String> coinImageUrls = {
    'bitcoin': '$_iconBase/btc.png',
    'ethereum': '$_iconBase/eth.png',
    'binancecoin': '$_iconBase/bnb.png',
    'matic-network': '$_iconBase/matic.png',
    'solana': '$_iconBase/sol.png',
    'ripple': '$_iconBase/xrp.png',
    'cardano': '$_iconBase/ada.png',
    'dogecoin': '$_iconBase/doge.png',
    'usd-coin': '$_iconBase/usdc.png',
    'litecoin': '$_iconBase/ltc.png',
  };

  // ── Supported chains ────────────────────────────────────────────────────
  static const String ethereumMainnet =
      'https://mainnet.infura.io/v3/YOUR_PROJECT_ID';
  static const String bscMainnet = 'https://bsc-dataseed.binance.org/';

  // ── Supported tokens (coin IDs) ─────────────────────────────────────────
  static const List<String> defaultCoinIds = [
    'bitcoin',
    'ethereum',
    'binancecoin',
    'matic-network',
    'usd-coin',
    'ripple',
    'solana',
    'cardano',
    'dogecoin',
    'litecoin',
  ];

  // ── Security ─────────────────────────────────────────────────────────────
  static const Duration autoLockTimeout = Duration(minutes: 3);
  static const int pinLength = 6;
  static const int maxPinAttempts = 5;
  static const int seedPhraseWordCount = 12;

  // ── Hive box names (non-sensitive data only) ─────────────────────────────
  static const String tokenCacheBox = 'token_cache';
  static const String transactionHistoryBox = 'tx_history';
  static const String settingsBox = 'settings';
}
