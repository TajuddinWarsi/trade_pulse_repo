import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trade_pulse/app/constants/app_colors.dart';
import 'package:trade_pulse/core/utils/decimal_extensions.dart';
import 'package:trade_pulse/core/widgets/price_flash_widget.dart';
import 'package:trade_pulse/features/market/presentation/providers/market_providers.dart';
import 'package:trade_pulse/features/stocks/domain/stock.dart';

class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockRepo = ref.watch(stockMasterRepositoryProvider);
    final allStocks = stockRepo.getAllStocks();
    final isStressMode = ref.watch(stressTestModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Live Market Overview',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              'NIFTY 50 / Indian Equities',
              style: TextStyle(fontSize: 12, color: AppColors.darkTextSecondary),
            ),
          ],
        ),
        actions: [
          // Stress Test Mode Toggle Button
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: FilterChip(
              avatar: Icon(
                isStressMode ? Icons.bolt : Icons.bolt_outlined,
                color: isStressMode ? Colors.amber : AppColors.darkTextSecondary,
                size: 18,
              ),
              label: Text(
                isStressMode ? '50 Ticks/s' : 'Normal',
                style: TextStyle(
                  color: isStressMode ? Colors.amber : AppColors.darkTextSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              selected: isStressMode,
              selectedColor: Colors.amber.withValues(alpha: 0.2),
              backgroundColor: AppColors.darkSurfaceVariant,
              side: BorderSide(
                color: isStressMode ? Colors.amber : AppColors.darkDivider,
              ),
              onSelected: (_) {
                ref.read(stressTestModeProvider.notifier).toggle();
              },
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          if (isStressMode)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              color: Colors.amber.withValues(alpha: 0.15),
              child: const Row(
                children: [
                  Icon(Icons.speed, color: Colors.amber, size: 16),
                  SizedBox(width: 8),
                  Text(
                    'High-Frequency Stress Test Mode Active (50+ Ticks/Second)',
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: allStocks.length,
              separatorBuilder: (context, index) => const SizedBox(height: 2),
              itemBuilder: (context, index) {
                final stockId = allStocks[index].id;
                return MarketStockRow(
                  key: ValueKey('market_row_$stockId'),
                  stockId: stockId,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class MarketStockRow extends ConsumerWidget {
  final String stockId;

  const MarketStockRow({
    super.key,
    required this.stockId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Granular selection: Rebuilds ONLY when this specific stock changes
    final stock = ref.watch(stockPriceProvider(stockId));
    if (stock == null) return const SizedBox.shrink();

    final isPositive = stock.priceChange >= Decimal.zero;
    final changeColor = isPositive ? AppColors.positive : AppColors.negative;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.push('/trade?stockId=${stock.id}');
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              // Symbol & Company
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          stock.symbol,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: AppColors.darkTextPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.darkSurfaceVariant,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'NSE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.darkTextSecondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      stock.companyName,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.darkTextSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),

              // Price & Price Movement Flash Indicator
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PriceFlashWidget(
                    text: stock.currentLtp.toCurrency(),
                    direction: stock.lastDirection,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPositive ? Icons.arrow_drop_up : Icons.arrow_drop_down,
                        color: changeColor,
                        size: 16,
                      ),
                      Text(
                        '${stock.priceChange.toSignedCurrency(decimalPlaces: 2)} (${stock.percentageChange.toSignedPercentage(decimalPlaces: 2)})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: changeColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right,
                color: AppColors.darkTextSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
