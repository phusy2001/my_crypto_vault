import 'package:flutter/material.dart';

import '../../../core/utils/format_utils.dart';
import '../../../domain/entities/transaction.dart';

/// Reusable list tile shown in both the dashboard History tab and
/// the standalone TransactionHistoryPage.
class TransactionListTile extends StatelessWidget {
  final Transaction tx;
  const TransactionListTile({super.key, required this.tx});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isIncoming = tx.isIncoming;

    final amountColor = isIncoming ? Colors.green : cs.onSurface;
    final amountPrefix = isIncoming ? '+' : '-';
    final icon =
        isIncoming ? Icons.arrow_downward_rounded : Icons.arrow_upward_rounded;
    final iconBg =
        isIncoming ? Colors.green.withAlpha(30) : cs.primaryContainer;
    final iconColor = isIncoming ? Colors.green : cs.primary;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: CircleAvatar(
        backgroundColor: iconBg,
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            isIncoming ? 'Received' : 'Sent',
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
          Text(
            '$amountPrefix${FormatUtils.formatCrypto(tx.amount, tx.symbol)}',
            style: TextStyle(fontWeight: FontWeight.w600, color: amountColor),
          ),
        ],
      ),
      subtitle: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _shortAddress(isIncoming ? tx.fromAddress : tx.toAddress),
            style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
          ),
          Row(
            children: [
              TransactionStatusBadge(status: tx.status),
              const SizedBox(width: 8),
              Text(
                FormatUtils.formatShortDate(tx.timestamp),
                style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
      onTap: () => _showDetail(context),
    );
  }

  void _showDetail(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (_) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Drag handle
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      color: cs.outlineVariant,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                Text(
                  tx.isIncoming ? 'Received' : 'Sent',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  FormatUtils.formatDate(tx.timestamp),
                  style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
                ),
                const SizedBox(height: 20),
                _DetailRow(
                  label: 'Amount',
                  value: FormatUtils.formatCrypto(tx.amount, tx.symbol),
                ),
                _DetailRow(
                  label: 'Fee',
                  value: '${tx.feeEth.toStringAsFixed(6)} ETH',
                ),
                _DetailRow(
                  label: tx.isIncoming ? 'From' : 'To',
                  value: tx.isIncoming ? tx.fromAddress : tx.toAddress,
                  mono: true,
                ),
                _DetailRow(
                  label: 'Status',
                  value:
                      tx.status.name[0].toUpperCase() +
                      tx.status.name.substring(1),
                ),
                _DetailRow(label: 'Hash', value: tx.hash, mono: true),
                if (tx.blockNumber != null)
                  _DetailRow(label: 'Block', value: '#${tx.blockNumber}'),
              ],
            ),
          ),
    );
  }

  String _shortAddress(String address) {
    if (address.length < 12) return address;
    return '${address.substring(0, 6)}…${address.substring(address.length - 4)}';
  }
}

/// Small colour-coded badge showing a transaction's confirmation status.
class TransactionStatusBadge extends StatelessWidget {
  final TransactionStatus status;
  const TransactionStatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (color, label) = switch (status) {
      TransactionStatus.confirmed => (Colors.green, 'Confirmed'),
      TransactionStatus.pending => (Colors.orange, 'Pending'),
      TransactionStatus.failed => (Colors.red, 'Failed'),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool mono;

  const _DetailRow({
    required this.label,
    required this.value,
    this.mono = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontFamily: mono ? 'monospace' : null,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
