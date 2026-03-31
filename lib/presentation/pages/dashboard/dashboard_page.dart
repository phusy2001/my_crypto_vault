import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/format_utils.dart';
import '../../blocs/wallet/wallet_bloc.dart';
import '../../blocs/wallet/wallet_event.dart';
import '../../blocs/wallet/wallet_state.dart';
import '../../blocs/market/market_bloc.dart';
import '../../blocs/market/market_event.dart';
import '../../blocs/market/market_state.dart';
import '../../blocs/transaction/transaction_bloc.dart';
import '../../blocs/transaction/transaction_event.dart';
import '../../blocs/transaction/transaction_state.dart';
import '../../router/app_router.dart' show AppRoutes, routeObserver;
import '../../widgets/market/coin_list_tile.dart';
import '../../widgets/transaction/transaction_list_tile.dart';
import '../../widgets/wallet/token_list_tile.dart';
import '../transaction/transaction_history_page.dart'
    show TransactionEmptyState;

enum _TokenSort { name, value, change }

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with WidgetsBindingObserver, RouteAware {
  int _tab = 0;
  _TokenSort _sortOption = _TokenSort.value;
  bool _favoritesOnly = false;
  late final MarketBloc _marketBloc;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _marketBloc = context.read<MarketBloc>();

    // Wallet: only load if not already loaded (SplashPage may have loaded it)
    final walletState = context.read<WalletBloc>().state;
    if (walletState is! WalletLoaded) {
      context.read<WalletBloc>().add(const WalletLoadRequested());
    }

    // Market: initial fetch + start 30s polling ticker
    _startMarketTicker();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  /// Called when a route was popped and this page is now visible again.
  @override
  void didPopNext() {
    // Refresh wallet balances in case a send occurred on the child route.
    context.read<WalletBloc>().add(const WalletLoadRequested());
    // Re-fetch market snapshot so the list is up to date immediately.
    _marketBloc.add(const MarketLoadRequested());
    // Reload transaction history in case a new send was just completed.
    context.read<TransactionBloc>().add(
      const TransactionHistoryLoadRequested(),
    );
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    WidgetsBinding.instance.removeObserver(this);
    // Stop polling when leaving the dashboard
    _marketBloc.add(const MarketTickerStopped());
    super.dispose();
  }

  // Pause polling when app goes to background, resume when it returns
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _startMarketTicker();
    } else if (state == AppLifecycleState.paused) {
      _marketBloc.add(const MarketTickerStopped());
    }
  }

  void _startMarketTicker() {
    // Fetch Binance REST snapshot first, then open the WS stream
    if (_marketBloc.state is! MarketLoaded) {
      _marketBloc.add(const MarketLoadRequested());
    }
    _marketBloc.add(const MarketTickerStarted());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MyCryptoVault'),
        actions: [
          // Live update indicator in the app bar
          BlocBuilder<MarketBloc, MarketState>(
            builder: (context, state) {
              if (state is MarketLoaded && state.isRefreshing) {
                return const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: SizedBox.square(
                    dimension: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_rounded),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.settings),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh:
            () async =>
                context.read<MarketBloc>().add(const MarketLoadRequested()),
        child: CustomScrollView(
          slivers: [
            // ── Balance card ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: BlocBuilder<WalletBloc, WalletState>(
                builder: (context, state) {
                  final balance =
                      state is WalletLoaded ? state.totalBalanceUsd : 0.0;
                  final address =
                      state is WalletLoaded ? state.wallet.address : '';
                  return _BalanceCard(balanceUsd: balance, address: address);
                },
              ),
            ),

            // ── Quick actions ─────────────────────────────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed:
                            () => Navigator.pushNamed(context, AppRoutes.send),
                        icon: const Icon(Icons.arrow_upward_rounded),
                        label: const Text('Send'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed:
                            () =>
                                Navigator.pushNamed(context, AppRoutes.receive),
                        icon: const Icon(Icons.arrow_downward_rounded),
                        label: const Text('Receive'),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 16)),

            // ── Tab switcher + last-updated timestamp ─────────────────────
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 0, label: Text('Assets')),
                        ButtonSegment(value: 1, label: Text('Market')),
                        ButtonSegment(value: 2, label: Text('History')),
                      ],
                      selected: {_tab},
                      onSelectionChanged: (v) {
                        final tab = v.first;
                        setState(() => _tab = tab);
                        if (tab == 2) {
                          context.read<TransactionBloc>().add(
                            const TransactionHistoryLoadRequested(),
                          );
                        }
                      },
                    ),
                    // Filter + sort controls for the Assets tab
                    if (_tab == 0)
                      Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Row(
                          children: [
                            FilterChip(
                              label: const Text('Favorites'),
                              avatar: const Icon(
                                Icons.star_rounded,
                                size: 16,
                                color: Colors.amber,
                              ),
                              showCheckmark: false,
                              selected: _favoritesOnly,
                              onSelected:
                                  (v) => setState(() => _favoritesOnly = v),
                            ),
                            const Spacer(),
                            PopupMenuButton<_TokenSort>(
                              initialValue: _sortOption,
                              onSelected:
                                  (v) => setState(() => _sortOption = v),
                              itemBuilder:
                                  (_) => const [
                                    PopupMenuItem(
                                      value: _TokenSort.value,
                                      child: Text('Sort by Value'),
                                    ),
                                    PopupMenuItem(
                                      value: _TokenSort.name,
                                      child: Text('Sort by Name'),
                                    ),
                                    PopupMenuItem(
                                      value: _TokenSort.change,
                                      child: Text('Sort by 24h Change'),
                                    ),
                                  ],
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    switch (_sortOption) {
                                      _TokenSort.value => 'Value',
                                      _TokenSort.name => 'Name',
                                      _TokenSort.change => '24h Change',
                                    },
                                    style:
                                        Theme.of(context).textTheme.labelMedium,
                                  ),
                                  const Icon(
                                    Icons.arrow_drop_down_rounded,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    // Show last updated time under the Market tab
                    if (_tab == 1)
                      BlocBuilder<MarketBloc, MarketState>(
                        builder: (context, state) {
                          if (state is! MarketLoaded) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.circle,
                                  size: 8,
                                  color: Colors.green,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  'Updated ${FormatUtils.formatDate(state.lastUpdated)}',
                                  style: Theme.of(
                                    context,
                                  ).textTheme.labelSmall?.copyWith(
                                    color:
                                        Theme.of(
                                          context,
                                        ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                  ],
                ),
              ),
            ),

            const SliverToBoxAdapter(child: SizedBox(height: 12)),

            // ── Content ───────────────────────────────────────────────────
            _buildTabContent(),
          ],
        ),
      ),
    );
  }

  Widget _buildTabContent() {
    if (_tab == 0) {
      return BlocBuilder<WalletBloc, WalletState>(
        builder: (context, state) {
          if (state is WalletLoading) {
            return const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is WalletLoaded) {
            var tokens = state.tokens.toList();
            if (_favoritesOnly) {
              tokens = tokens.where((t) => t.isFavorite).toList();
            }
            switch (_sortOption) {
              case _TokenSort.name:
                tokens.sort((a, b) => a.name.compareTo(b.name));
              case _TokenSort.value:
                tokens.sort((a, b) => b.balanceUsd.compareTo(a.balanceUsd));
              case _TokenSort.change:
                tokens.sort((a, b) => b.change24h.compareTo(a.change24h));
            }
            if (tokens.isEmpty) {
              return const SliverFillRemaining(
                child: Center(
                  child: Text('No tokens match the current filter.'),
                ),
              );
            }
            return SliverList.builder(
              itemCount: tokens.length,
              itemBuilder:
                  (_, i) => TokenListTile(
                    token: tokens[i],
                    onFavoriteToggle:
                        () => context.read<WalletBloc>().add(
                          WalletTokenFavoriteToggled(tokens[i].id),
                        ),
                  ),
            );
          }
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        },
      );
    }
    if (_tab == 1) {
      return BlocBuilder<MarketBloc, MarketState>(
        builder: (context, state) {
          if (state is MarketLoading) {
            return const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            );
          }
          if (state is MarketLoaded) {
            return SliverList.builder(
              itemCount: state.coins.length,
              itemBuilder:
                  (_, i) => CoinListTile(
                    coin: state.coins[i],
                    onTap:
                        () => Navigator.pushNamed(
                          context,
                          AppRoutes.coinDetail,
                          arguments: state.coins[i].id,
                        ),
                  ),
            );
          }
          if (state is MarketError) {
            if (state.previousCoins.isNotEmpty) {
              return SliverList.builder(
                itemCount: state.previousCoins.length,
                itemBuilder:
                    (_, i) => CoinListTile(
                      coin: state.previousCoins[i],
                      onTap:
                          () => Navigator.pushNamed(
                            context,
                            AppRoutes.coinDetail,
                            arguments: state.previousCoins[i].id,
                          ),
                    ),
              );
            }
            return SliverFillRemaining(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.wifi_off_rounded, size: 40),
                    const SizedBox(height: 12),
                    Text(state.message),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed:
                          () => context.read<MarketBloc>().add(
                            const MarketLoadRequested(),
                          ),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }
          return const SliverToBoxAdapter(child: SizedBox.shrink());
        },
      );
    }
    // _tab == 2 — History
    return BlocBuilder<TransactionBloc, TransactionState>(
      builder: (context, state) {
        if (state is TransactionLoading) {
          return const SliverFillRemaining(
            child: Center(child: CircularProgressIndicator()),
          );
        }
        if (state is TransactionHistoryLoaded) {
          if (state.transactions.isEmpty) {
            return const SliverFillRemaining(child: TransactionEmptyState());
          }
          return SliverList.separated(
            itemCount: state.transactions.length,
            separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
            itemBuilder:
                (_, i) => TransactionListTile(tx: state.transactions[i]),
          );
        }
        if (state is TransactionError) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.wifi_off_rounded, size: 40),
                  const SizedBox(height: 12),
                  Text(state.message),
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
            ),
          );
        }
        return const SliverFillRemaining(child: TransactionEmptyState());
      },
    );
  }
}

class _BalanceCard extends StatelessWidget {
  final double balanceUsd;
  final String address;

  const _BalanceCard({required this.balanceUsd, required this.address});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [cs.primary, cs.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Balance',
            style: TextStyle(color: cs.onPrimary.withAlpha(180), fontSize: 14),
          ),
          const SizedBox(height: 6),
          Text(
            FormatUtils.formatUsd(balanceUsd),
            style: Theme.of(context).textTheme.headlineLarge?.copyWith(
              color: cs.onPrimary,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (address.isNotEmpty) ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: () {},
              child: Row(
                children: [
                  Icon(
                    Icons.copy_rounded,
                    size: 14,
                    color: cs.onPrimary.withAlpha(180),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${address.substring(0, 6)}...${address.substring(address.length - 4)}',
                    style: TextStyle(
                      color: cs.onPrimary.withAlpha(180),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
