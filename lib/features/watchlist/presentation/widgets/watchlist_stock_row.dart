import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:trade_pulse/app/constants/app_colors.dart';
import 'package:trade_pulse/core/utils/decimal_extensions.dart';
import 'package:trade_pulse/core/widgets/price_flash_widget.dart';
import 'package:trade_pulse/features/market/presentation/providers/market_providers.dart';

class WatchlistStockRow extends ConsumerWidget {
  final String stockId;
  final int index;

  const WatchlistStockRow({
    super.key,
    required this.stockId,
    required this.index,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Granular Riverpod selector: Only rebuild this row when this stock updates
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
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // Reorder handle
              ReorderableDragStartListener(
                index: index,
                child: const Padding(
                  padding: EdgeInsets.only(right: 12),
                  child: Icon(
                    Icons.drag_handle,
                    color: AppColors.darkTextSecondary,
                    size: 20,
                  ),
                ),
              ),

              // Symbol & Company
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      stock.symbol,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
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

              // Price & Change
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  PriceFlashWidget(
                    text: stock.currentLtp.toCurrency(),
                    direction: stock.lastDirection,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: AppColors.darkTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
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
            ],
          ),
        ),
      ),
    );
  }
}
