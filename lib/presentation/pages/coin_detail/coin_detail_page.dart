import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/format_utils.dart';
import '../../blocs/market/market_bloc.dart';
import '../../blocs/market/market_event.dart';
import '../../blocs/market/market_state.dart';

class CoinDetailPage extends StatefulWidget {
  final String coinId;
  const CoinDetailPage({super.key, required this.coinId});

  @override
  State<CoinDetailPage> createState() => _CoinDetailPageState();
}

class _CoinDetailPageState extends State<CoinDetailPage> {
  int _selectedDays = 7;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  void _loadDetail() {
    context.read<MarketBloc>().add(MarketCoinDetailRequested(
          coinId: widget.coinId,
          days: _selectedDays,
        ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.coinId.toUpperCase())),
      body: BlocBuilder<MarketBloc, MarketState>(
        builder: (context, state) {
          if (state is MarketLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is MarketError) {
            return Center(child: Text(state.message));
          }
          if (state is! MarketCoinDetailLoaded) {
            return const SizedBox.shrink();
          }

          final coin = state.coin;
          final history = state.priceHistory;
          final spots = history.asMap().entries.map((e) {
            return FlSpot(e.key.toDouble(), e.value.last);
          }).toList();

          final isPositive = coin.isPositive;
          final chartColor = isPositive ? Colors.green : Colors.red;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // ── Price header ───────────────────────────────────────
                Text(
                  coin.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      FormatUtils.formatUsd(coin.currentPrice),
                      style: Theme.of(context)
                          .textTheme
                          .headlineMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      FormatUtils.formatPercent(
                          coin.priceChangePercent24h),
                      style: TextStyle(
                        color: isPositive ? Colors.green : Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // ── Chart ──────────────────────────────────────────────
                if (spots.isNotEmpty)
                  SizedBox(
                    height: 200,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: false),
                        titlesData: const FlTitlesData(show: false),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: chartColor,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: chartColor.withAlpha(30),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 12),

                // ── Period selector ────────────────────────────────────
                SegmentedButton<int>(
                  segments: const [
                    ButtonSegment(value: 1, label: Text('1D')),
                    ButtonSegment(value: 7, label: Text('7D')),
                    ButtonSegment(value: 30, label: Text('1M')),
                    ButtonSegment(value: 365, label: Text('1Y')),
                  ],
                  selected: {_selectedDays},
                  onSelectionChanged: (v) {
                    setState(() => _selectedDays = v.first);
                    _loadDetail();
                  },
                ),
                const SizedBox(height: 24),

                // ── Stats ──────────────────────────────────────────────
                _StatRow(
                    label: 'Market Cap',
                    value: FormatUtils.formatUsd(coin.marketCap)),
                _StatRow(
                    label: '24h Volume',
                    value: FormatUtils.formatUsd(coin.volume24h)),
                _StatRow(
                    label: 'Rank',
                    value: '#${coin.marketCapRank}'),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final String label;
  final String value;
  const _StatRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
