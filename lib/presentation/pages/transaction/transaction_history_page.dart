import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocs/transaction/transaction_bloc.dart';
import '../../blocs/transaction/transaction_event.dart';
import '../../blocs/transaction/transaction_state.dart';
import '../../widgets/transaction/transaction_list_tile.dart';

class TransactionHistoryPage extends StatefulWidget {
  const TransactionHistoryPage({super.key});

  @override
  State<TransactionHistoryPage> createState() => _TransactionHistoryPageState();
}

class _TransactionHistoryPageState extends State<TransactionHistoryPage> {
  @override
  void initState() {
    super.initState();
    context.read<TransactionBloc>().add(
      const TransactionHistoryLoadRequested(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
      body: BlocBuilder<TransactionBloc, TransactionState>(
        builder: (context, state) {
          if (state is TransactionLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is TransactionHistoryLoaded) {
            if (state.transactions.isEmpty) {
              return const TransactionEmptyState();
            }
            return RefreshIndicator(
              onRefresh:
                  () async => context.read<TransactionBloc>().add(
                    const TransactionHistoryLoadRequested(),
                  ),
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: state.transactions.length + (state.hasMore ? 1 : 0),
                separatorBuilder: (_, i) {
                  if (i >= state.transactions.length - 1) {
                    return const SizedBox.shrink();
                  }
                  return const Divider(height: 1, indent: 72);
                },
                itemBuilder: (_, i) {
                  if (i == state.transactions.length) {
                    // Footer spinner became visible — trigger next page.
                    if (!state.isLoadingMore) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (context.mounted) {
                          context.read<TransactionBloc>().add(
                            const TransactionHistoryLoadMoreRequested(),
                          );
                        }
                      });
                    }
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  return TransactionListTile(tx: state.transactions[i]);
                },
              ),
            );
          }
          if (state is TransactionError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 40),
                  const SizedBox(height: 12),
                  Text(state.message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed:
                        () => context.read<TransactionBloc>().add(
                          const TransactionHistoryLoadRequested(),
                        ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }
          return const TransactionEmptyState();
        },
      ),
    );
  }
}

class TransactionEmptyState extends StatelessWidget {
  const TransactionEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long_rounded,
            size: 56,
            color: cs.onSurfaceVariant.withAlpha(120),
          ),
          const SizedBox(height: 16),
          Text(
            'No transactions yet',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          Text(
            'Your send & receive history will appear here',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
