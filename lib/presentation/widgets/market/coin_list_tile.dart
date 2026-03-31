import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/format_utils.dart';
import '../../../domain/entities/market_coin.dart';

class CoinListTile extends StatelessWidget {
  final MarketCoin coin;
  final VoidCallback? onTap;

  const CoinListTile({super.key, required this.coin, this.onTap});

  @override
  Widget build(BuildContext context) {
    final isPositive = coin.isPositive;
    final changeColor = isPositive ? Colors.green : Colors.red;

    return ListTile(
      onTap: onTap,
      leading: CachedNetworkImage(
        imageUrl: coin.imageUrl,
        width: 40,
        height: 40,
        imageBuilder: (_, img) => CircleAvatar(backgroundImage: img),
        placeholder: (_, _) =>
            const CircleAvatar(child: Icon(Icons.currency_bitcoin)),
        errorWidget: (_, _, _) =>
            const CircleAvatar(child: Icon(Icons.currency_bitcoin)),
      ),
      title: Text(coin.name, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(coin.symbol),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            FormatUtils.formatUsd(coin.currentPrice),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            FormatUtils.formatPercent(coin.priceChangePercent24h),
            style: TextStyle(color: changeColor, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
