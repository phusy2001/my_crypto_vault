import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/format_utils.dart';
import '../../../domain/entities/token.dart';

class TokenListTile extends StatelessWidget {
  final Token token;
  final VoidCallback? onTap;
  final VoidCallback? onFavoriteToggle;

  const TokenListTile({
    super.key,
    required this.token,
    this.onTap,
    this.onFavoriteToggle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget leading =
        token.imageUrl != null && token.imageUrl!.isNotEmpty
            ? CachedNetworkImage(
              imageUrl: token.imageUrl!,
              width: 40,
              height: 40,
              imageBuilder: (_, img) => CircleAvatar(backgroundImage: img),
              placeholder: (_, _) => _LoadingAvatar(cs: cs),
              errorWidget:
                  (_, _, _) => _LetterAvatar(symbol: token.symbol, cs: cs),
            )
            : _LetterAvatar(symbol: token.symbol, cs: cs);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            leading,
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    token.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    FormatUtils.formatCrypto(token.balance, token.symbol),
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  FormatUtils.formatUsd(token.balanceUsd),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                if (token.change24h != 0)
                  Text(
                    FormatUtils.formatPercent(token.change24h),
                    style: TextStyle(
                      color: token.change24h >= 0 ? Colors.green : Colors.red,
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onFavoriteToggle,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  token.isFavorite
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: token.isFavorite ? Colors.amber : cs.outline,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadingAvatar extends StatelessWidget {
  final ColorScheme cs;

  const _LoadingAvatar({required this.cs});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: CircleAvatar(
        backgroundColor: cs.primaryContainer,
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: cs.onPrimaryContainer,
          ),
        ),
      ),
    );
  }
}

class _LetterAvatar extends StatelessWidget {
  final String symbol;
  final ColorScheme cs;

  const _LetterAvatar({required this.symbol, required this.cs});

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      backgroundColor: cs.primaryContainer,
      child: Text(
        symbol.isNotEmpty ? symbol[0] : '?',
        style: TextStyle(
          color: cs.onPrimaryContainer,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
