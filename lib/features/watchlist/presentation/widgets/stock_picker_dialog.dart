import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_pulse/app/constants/app_colors.dart';
import 'package:trade_pulse/core/utils/decimal_extensions.dart';
import 'package:trade_pulse/features/market/presentation/providers/market_providers.dart';
import 'package:trade_pulse/features/stocks/data/stock_master_repository.dart';

class StockPickerDialog extends ConsumerWidget {
  final List<String> existingStockIds;
  final ValueChanged<String> onStockSelected;

  const StockPickerDialog({
    super.key,
    required this.existingStockIds,
    required this.onStockSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stockRepo = ref.watch(stockMasterRepositoryProvider);
    final allStocks = stockRepo.getAllStocks();
    final marketFeed = ref.watch(marketFeedProvider);

    return AlertDialog(
      backgroundColor: AppColors.darkSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: const Text(
        'Add Stock to Watchlist',
        style: TextStyle(fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: double.maxFinite,
        height: 380,
        child: ListView.separated(
          shrinkWrap: true,
          itemCount: allStocks.length,
          separatorBuilder: (context, index) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final stock = allStocks[index];
            final liveStock = marketFeed[stock.id] ?? stock;
            final isAdded = existingStockIds.contains(stock.id);

            return ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              title: Text(
                stock.symbol,
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              subtitle: Text(
                stock.companyName,
                style: const TextStyle(color: AppColors.darkTextSecondary, fontSize: 12),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    liveStock.currentLtp.toCurrency(),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(width: 12),
                  isAdded
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.darkSurfaceVariant,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'Added',
                            style: TextStyle(
                              color: AppColors.darkTextSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      : ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                            minimumSize: Size.zero,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                          onPressed: () {
                            onStockSelected(stock.id);
                            Navigator.of(context).pop();
                          },
                          child: const Text('Add'),
                        ),
                ],
              ),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}
