import 'package:intl/intl.dart';

/// Formatting helpers for amounts, currencies, and dates.
class FormatUtils {
  FormatUtils._();

  static final _usdFormatter = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
  static final _cryptoFormatter = NumberFormat('#,##0.########');
  static final _percentFormatter = NumberFormat('+#,##0.00;-#,##0.00');

  static String formatUsd(double amount) => _usdFormatter.format(amount);

  static String formatCrypto(double amount, String symbol) =>
      '${_cryptoFormatter.format(amount)} $symbol';

  static String formatPercent(double percent) =>
      '${_percentFormatter.format(percent)}%';

  static String formatDate(DateTime date) =>
      DateFormat('MMM d, y · h:mm a').format(date);

  static String formatShortDate(DateTime date) =>
      DateFormat('MMM d').format(date);

  /// Converts a BigInt wei amount to an ETH double value.
  static double weiToEther(BigInt wei) =>
      wei / BigInt.from(10).pow(18);
}
