import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trade_pulse/app/constants/app_colors.dart';
import 'package:trade_pulse/core/utils/decimal_extensions.dart';
import 'package:trade_pulse/core/widgets/price_flash_widget.dart';
import 'package:trade_pulse/features/holdings/domain/holding.dart';
import 'package:trade_pulse/features/market/presentation/providers/market_providers.dart';
import 'package:trade_pulse/features/stocks/domain/stock.dart';
import 'package:trade_pulse/features/trading/presentation/providers/trading_providers.dart';

enum HoldingsSortType { pnl, symbol, marketValue }

class HoldingsScreen extends ConsumerStatefulWidget {
  const HoldingsScreen({super.key});

  @override
  ConsumerState<HoldingsScreen> createState() => _HoldingsScreenState();
}

class _HoldingsScreenState extends ConsumerState<HoldingsScreen> {
  HoldingsSortType _sortType = HoldingsSortType.pnl;

  @override
  Widget build(BuildContext context) {
    final holdings = ref.watch(holdingsProvider);
    final marketFeed = ref.watch(marketFeedProvider);
    final stockRepo = ref.watch(stockMasterRepositoryProvider);

    // Filter valid holdings (qty > 0)
    final validHoldings = holdings.where((h) => h.quantity > 0).toList();

    // Portfolio aggregate financial calculations using Decimal
    Decimal totalInvested = Decimal.zero;
    Decimal totalCurrentValue = Decimal.zero;

    for (final holding in validHoldings) {
      final stock = marketFeed[holding.stockId] ?? stockRepo.getStockById(holding.stockId);
      final ltp = stock?.currentLtp ?? holding.averageCost;
      totalInvested += holding.getInvestedValue();
      totalCurrentValue += holding.getCurrentValue(ltp);
    }

    final totalPnl = totalCurrentValue - totalInvested;
    final totalPnlPercent = totalInvested == Decimal.zero
        ? Decimal.zero
        : Decimal.parse(
            ((totalPnl.toDouble() / totalInvested.toDouble()) * 100).toStringAsFixed(4),
          );

    final isTotalPnlPositive = totalPnl >= Decimal.zero;
    final totalPnlColor = isTotalPnlPositive ? AppColors.positive : AppColors.negative;

    // Dynamic sorting
    final sortedHoldings = List<Holding>.from(validHoldings);
    sortedHoldings.sort((a, b) {
      final stockA = marketFeed[a.stockId] ?? stockRepo.getStockById(a.stockId);
      final stockB = marketFeed[b.stockId] ?? stockRepo.getStockById(b.stockId);
      final ltpA = stockA?.currentLtp ?? a.averageCost;
      final ltpB = stockB?.currentLtp ?? b.averageCost;

      switch (_sortType) {
        case HoldingsSortType.pnl:
          final pnlA = a.getPnl(ltpA);
          final pnlB = b.getPnl(ltpB);
          return pnlB.compareTo(pnlA); // Descending P&L
        case HoldingsSortType.symbol:
          final symA = stockA?.symbol ?? a.stockId;
          final symB = stockB?.symbol ?? b.stockId;
          return symA.compareTo(symB); // Alphabetical
        case HoldingsSortType.marketValue:
          final valA = a.getCurrentValue(ltpA);
          final valB = b.getCurrentValue(ltpB);
          return valB.compareTo(valA); // Descending Value
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Portfolio Holdings'),
        actions: [
          PopupMenuButton<HoldingsSortType>(
            icon: const Icon(Icons.sort),
            tooltip: 'Sort Holdings',
            color: AppColors.darkSurface,
            onSelected: (type) {
              setState(() {
                _sortType = type;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: HoldingsSortType.pnl,
                child: Row(
                  children: [
                    Icon(Icons.trending_up, size: 18),
                    SizedBox(width: 8),
                    Text('Sort by P&L (High to Low)'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: HoldingsSortType.symbol,
                child: Row(
                  children: [
                    Icon(Icons.sort_by_alpha, size: 18),
                    SizedBox(width: 8),
                    Text('Sort by Symbol (A to Z)'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: HoldingsSortType.marketValue,
                child: Row(
                  children: [
                    Icon(Icons.attach_money, size: 18),
                    SizedBox(width: 8),
                    Text('Sort by Market Value'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: validHoldings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.pie_chart_outline,
                    size: 64,
                    color: AppColors.darkTextSecondary,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No holdings in your portfolio',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.darkTextSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => context.go('/market'),
                    icon: const Icon(Icons.trending_up),
                    label: const Text('Explore Live Market'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Portfolio Summary Header Card
                Card(
                  margin: const EdgeInsets.all(12),
                  color: AppColors.darkSurfaceVariant,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Invested Amount',
                                  style: TextStyle(
                                      color: AppColors.darkTextSecondary, fontSize: 12),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  totalInvested.toCurrency(),
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                const Text(
                                  'Current Value',
                                  style: TextStyle(
                                      color: AppColors.darkTextSecondary, fontSize: 12),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  totalCurrentValue.toCurrency(),
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const Divider(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total P&L',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkTextPrimary,
                              ),
                            ),
                            Row(
                              children: [
                                Icon(
                                  isTotalPnlPositive
                                      ? Icons.arrow_drop_up
                                      : Icons.arrow_drop_down,
                                  color: totalPnlColor,
                                  size: 18,
                                ),
                                Text(
                                  '${totalPnl.toSignedCurrency()} (${totalPnlPercent.toSignedPercentage()})',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: totalPnlColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Holdings List View
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: sortedHoldings.length,
                    itemBuilder: (context, index) {
                      final holding = sortedHoldings[index];
                      return HoldingRowWidget(
                        key: ValueKey('holding_${holding.stockId}'),
                        holding: holding,
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class HoldingRowWidget extends ConsumerWidget {
  final Holding holding;

  const HoldingRowWidget({
    super.key,
    required this.holding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stock = ref.watch(stockPriceProvider(holding.stockId));
    final stockRepo = ref.watch(stockMasterRepositoryProvider);
    final fallbackStock = stockRepo.getStockById(holding.stockId);

    final currentLtp = stock?.currentLtp ?? fallbackStock?.initialPrice ?? holding.averageCost;
    final symbol = stock?.symbol ?? fallbackStock?.symbol ?? holding.stockId;
    final companyName = stock?.companyName ?? fallbackStock?.companyName ?? '';
    final direction = stock?.lastDirection ?? PriceDirection.unchanged;

    final currentValue = holding.getCurrentValue(currentLtp);
    final pnl = holding.getPnl(currentLtp);
    final pnlPercent = holding.getPnlPercentage(currentLtp);

    final isPnlPositive = pnl >= Decimal.zero;
    final pnlColor = isPnlPositive ? AppColors.positive : AppColors.negative;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.push('/trade?stockId=${holding.stockId}');
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              // Top Row: Symbol, Qty, Current Value & Flash LTP
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            symbol,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.darkTextPrimary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.darkSurfaceVariant,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              '${holding.quantity} Qty',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        companyName,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      PriceFlashWidget(
                        text: currentLtp.toCurrency(),
                        direction: direction,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Val: ${currentValue.toCurrency()}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.darkTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Divider(height: 16),

              // Bottom Row: Avg Cost vs P&L
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Avg Cost: ',
                        style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
                      ),
                      Text(
                        holding.averageCost.toCurrency(),
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: AppColors.darkTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text(
                        'P&L: ',
                        style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
                      ),
                      Icon(
                        isPnlPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                        color: pnlColor,
                        size: 16,
                      ),
                      Text(
                        '${pnl.toSignedCurrency()} (${pnlPercent.toSignedPercentage()})',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: pnlColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
