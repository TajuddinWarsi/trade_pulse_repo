import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_pulse/app/constants/app_colors.dart';
import 'package:trade_pulse/features/watchlist/presentation/providers/watchlist_notifier.dart';
import 'package:trade_pulse/features/watchlist/presentation/widgets/stock_picker_dialog.dart';
import 'package:trade_pulse/features/watchlist/presentation/widgets/watchlist_stock_row.dart';

class WatchlistScreen extends ConsumerStatefulWidget {
  const WatchlistScreen({super.key});

  @override
  ConsumerState<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends ConsumerState<WatchlistScreen> {
  void _showCreateWatchlistDialog() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.darkSurface,
          title: const Text('Create Watchlist'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Watchlist Name (e.g. IT Stocks)',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  ref.read(watchlistProvider.notifier).createWatchlist(name);
                  Navigator.pop(context);
                }
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  void _showRenameWatchlistDialog(String watchlistId, String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.darkSurface,
          title: const Text('Rename Watchlist'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'New Watchlist Name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();
                if (name.isNotEmpty) {
                  ref
                      .read(watchlistProvider.notifier)
                      .renameWatchlist(watchlistId, name);
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteWatchlistConfirm(String watchlistId, String name) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: AppColors.darkSurface,
          title: Text('Delete "$name"?'),
          content: const Text(
            'Are you sure you want to delete this watchlist? This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.negative,
              ),
              onPressed: () {
                ref.read(watchlistProvider.notifier).deleteWatchlist(watchlistId);
                Navigator.pop(context);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _openStockPicker(List<String> existingStockIds) {
    showDialog(
      context: context,
      builder: (context) {
        return StockPickerDialog(
          existingStockIds: existingStockIds,
          onStockSelected: (stockId) async {
            final added = await ref
                .read(watchlistProvider.notifier)
                .addStockToActiveWatchlist(stockId);
            if (!added && mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Stock is already in this watchlist'),
                  backgroundColor: AppColors.negative,
                  duration: Duration(seconds: 2),
                ),
              );
            }
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final watchlistState = ref.watch(watchlistProvider);
    final activeWl = watchlistState.activeWatchlist;

    return Scaffold(
      appBar: AppBar(
        title: activeWl == null
            ? const Text('Watchlist')
            : DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: activeWl.id,
                  dropdownColor: AppColors.darkSurface,
                  icon: const Icon(Icons.arrow_drop_down, color: AppColors.primary),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkTextPrimary,
                  ),
                  onChanged: (newId) {
                    if (newId != null) {
                      ref.read(watchlistProvider.notifier).selectWatchlist(newId);
                    }
                  },
                  items: watchlistState.watchlists.map((wl) {
                    return DropdownMenuItem<String>(
                      value: wl.id,
                      child: Text(wl.name),
                    );
                  }).toList(),
                ),
              ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            tooltip: 'New Watchlist',
            onPressed: _showCreateWatchlistDialog,
          ),
          if (activeWl != null) ...[
            IconButton(
              icon: const Icon(Icons.add_chart_outlined),
              tooltip: 'Add Stock',
              onPressed: () => _openStockPicker(activeWl.stockIds),
            ),
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert),
              color: AppColors.darkSurface,
              onSelected: (value) {
                if (value == 'rename') {
                  _showRenameWatchlistDialog(activeWl.id, activeWl.name);
                } else if (value == 'delete') {
                  _showDeleteWatchlistConfirm(activeWl.id, activeWl.name);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'rename',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 18),
                      SizedBox(width: 8),
                      Text('Rename Watchlist'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'delete',
                  enabled: watchlistState.watchlists.length > 1,
                  child: const Row(
                    children: [
                      Icon(Icons.delete, color: AppColors.negative, size: 18),
                      SizedBox(width: 8),
                      Text('Delete Watchlist', style: TextStyle(color: AppColors.negative)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      body: activeWl == null || activeWl.stockIds.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.show_chart,
                    size: 64,
                    color: AppColors.darkTextSecondary,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'No stocks in this watchlist',
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.darkTextSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () => _openStockPicker(activeWl?.stockIds ?? []),
                    icon: const Icon(Icons.add),
                    label: const Text('Add Stocks'),
                  ),
                ],
              ),
            )
          : ReorderableListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: activeWl.stockIds.length,
              onReorder: (oldIndex, newIndex) {
                ref
                    .read(watchlistProvider.notifier)
                    .reorderActiveWatchlistStocks(oldIndex, newIndex);
              },
              itemBuilder: (context, index) {
                final stockId = activeWl.stockIds[index];
                return Dismissible(
                  key: ValueKey('dismiss_$stockId'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: AppColors.negative,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    ref
                        .read(watchlistProvider.notifier)
                        .removeStockFromActiveWatchlist(stockId);
                  },
                  child: WatchlistStockRow(
                    key: ValueKey('row_$stockId'),
                    stockId: stockId,
                    index: index,
                  ),
                );
              },
            ),
    );
  }
}
