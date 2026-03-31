import 'package:equatable/equatable.dart';

class Token extends Equatable {
  final String id; // coin ID e.g. "ethereum"
  final String symbol; // e.g. "ETH"
  final String name; // e.g. "Ethereum"
  final String? imageUrl;
  final double balance; // user's balance
  final double priceUsd; // current price in USD
  final double change24h; // 24h % change
  final bool isFavorite;

  const Token({
    required this.id,
    required this.symbol,
    required this.name,
    this.imageUrl,
    this.balance = 0,
    this.priceUsd = 0,
    this.change24h = 0,
    this.isFavorite = false,
  });

  double get balanceUsd => balance * priceUsd;

  Token copyWith({
    double? balance,
    double? priceUsd,
    double? change24h,
    bool? isFavorite,
  }) => Token(
    id: id,
    symbol: symbol,
    name: name,
    imageUrl: imageUrl,
    balance: balance ?? this.balance,
    priceUsd: priceUsd ?? this.priceUsd,
    change24h: change24h ?? this.change24h,
    isFavorite: isFavorite ?? this.isFavorite,
  );

  @override
  List<Object?> get props => [id, symbol, name, balance, priceUsd, isFavorite];
}
