import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_pulse/app/constants/app_colors.dart';
import 'package:trade_pulse/core/utils/decimal_extensions.dart';
import 'package:trade_pulse/core/widgets/price_flash_widget.dart';
import 'package:trade_pulse/features/market/presentation/providers/market_providers.dart';
import 'package:trade_pulse/features/orders/domain/order_entity.dart';
import 'package:trade_pulse/features/trading/presentation/providers/trading_providers.dart';

class TradingTicketScreen extends ConsumerStatefulWidget {
  final String stockId;

  const TradingTicketScreen({
    super.key,
    required this.stockId,
  });

  @override
  ConsumerState<TradingTicketScreen> createState() => _TradingTicketScreenState();
}

class _TradingTicketScreenState extends ConsumerState<TradingTicketScreen> {
  OrderType _orderType = OrderType.buy;
  final TextEditingController _quantityController = TextEditingController(text: '1');
  bool _isSubmitting = false;

  int get _quantity {
    final parsed = int.tryParse(_quantityController.text.trim());
    return parsed ?? 0;
  }

  void _setQuantity(int qty) {
    setState(() {
      _quantityController.text = qty.toString();
    });
  }

  void _addQuantity(int delta) {
    final current = _quantity;
    final next = (current + delta).clamp(1, 100000);
    _setQuantity(next);
  }

  @override
  void dispose() {
    _quantityController.dispose();
    super.dispose();
  }

  Future<void> _submitOrder(Decimal currentLtp) async {
    if (_isSubmitting) return;

    final repo = ref.read(tradingRepositoryProvider);
    final stock = ref.read(stockPriceProvider(widget.stockId));
    if (stock == null) return;

    setState(() {
      _isSubmitting = true;
    });

    final result = _orderType == OrderType.buy
        ? await repo.executeBuyOrder(
            stock: stock,
            quantity: _quantity,
            executionPrice: currentLtp,
          )
        : await repo.executeSellOrder(
            stock: stock,
            quantity: _quantity,
            executionPrice: currentLtp,
          );

    setState(() {
      _isSubmitting = false;
    });

    if (result.success && result.order != null && mounted) {
      // Refresh state notifiers
      ref.read(walletProvider.notifier).refresh();
      ref.read(holdingsProvider.notifier).refresh();
      ref.read(ordersProvider.notifier).refresh();

      // Navigate back or to confirmation screen
      Navigator.of(context).pop();
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage ?? 'Order execution failed'),
          backgroundColor: AppColors.negative,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final stock = ref.watch(stockPriceProvider(widget.stockId));
    final walletBalance = ref.watch(walletProvider);
    final holdings = ref.watch(holdingsProvider);

    if (stock == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Trading Ticket')),
        body: const Center(child: Text('Stock not found')),
      );
    }

    final holding = holdings.where((h) => h.stockId == stock.id).firstOrNull;
    final heldQty = holding?.quantity ?? 0;

    final currentLtp = stock.currentLtp;
    final qtyDecimal = Decimal.fromInt(_quantity > 0 ? _quantity : 0);
    final projectedOrderValue = qtyDecimal * currentLtp;

    // Inline Validations
    String? validationError;
    if (_quantity <= 0) {
      validationError = 'Enter a valid positive quantity';
    } else if (_orderType == OrderType.buy && projectedOrderValue > walletBalance) {
      validationError = 'Insufficient wallet balance for this purchase';
    } else if (_orderType == OrderType.sell && heldQty == 0) {
      validationError = 'You do not hold any shares of ${stock.symbol} to sell';
    } else if (_orderType == OrderType.sell && _quantity > heldQty) {
      validationError = 'Cannot sell more than held quantity ($heldQty shares)';
    }

    final isValid = validationError == null && !_isSubmitting;
    final actionColor = _orderType == OrderType.buy ? AppColors.positive : AppColors.negative;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_orderType == OrderType.buy ? "Buy" : "Sell"} ${stock.symbol}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            Text(
              stock.companyName,
              style: const TextStyle(fontSize: 12, color: AppColors.darkTextSecondary),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Live Price Header Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Market Price (LTP)',
                          style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 13),
                        ),
                        Text(
                          'NSE Live Stream',
                          style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    PriceFlashWidget(
                      text: currentLtp.toCurrency(),
                      direction: stock.lastDirection,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Buy / Sell Segment Control
            Container(
              decoration: BoxDecoration(
                color: AppColors.darkSurfaceVariant,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(4),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _orderType = OrderType.buy;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _orderType == OrderType.buy ? AppColors.positive : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            'BUY',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _orderType = OrderType.sell;
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        decoration: BoxDecoration(
                          color: _orderType == OrderType.sell ? AppColors.negative : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Center(
                          child: Text(
                            'SELL',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Info bar (Wallet balance for Buy, Holding qty for Sell)
            Card(
              color: AppColors.darkSurfaceVariant,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(
                          _orderType == OrderType.buy ? Icons.account_balance_wallet : Icons.pie_chart,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _orderType == OrderType.buy ? 'Available Balance:' : 'Shares Held:',
                          style: const TextStyle(fontSize: 13, color: AppColors.darkTextSecondary),
                        ),
                      ],
                    ),
                    Text(
                      _orderType == OrderType.buy
                          ? walletBalance.toCurrency()
                          : '$heldQty shares',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkTextPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Quantity Input Box
            const Text(
              'Quantity (Shares)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                IconButton.filledTonal(
                  onPressed: () => _addQuantity(-1),
                  icon: const Icon(Icons.remove),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      hintText: 'Qty',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  onPressed: () => _addQuantity(1),
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Quick Qty Selectors
            Wrap(
              spacing: 8,
              children: [1, 5, 10, 50, 100].map((qty) {
                return ChoiceChip(
                  label: Text('+$qty'),
                  selected: false,
                  onSelected: (_) => _addQuantity(qty),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // Order Summary Box
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Executed Price',
                          style: TextStyle(color: AppColors.darkTextSecondary, fontSize: 14),
                        ),
                        Text(
                          currentLtp.toCurrency(),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Projected Order Value',
                          style: TextStyle(
                            color: AppColors.darkTextPrimary,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                        Text(
                          projectedOrderValue.toCurrency(),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                            color: actionColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Inline Validation Error Alert
            if (validationError != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.negativeLight,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.negative),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.negative, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        validationError,
                        style: const TextStyle(
                          color: AppColors.negative,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 24),

            // Submit Button
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: actionColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                disabledBackgroundColor: AppColors.darkSurfaceVariant,
              ),
              onPressed: isValid ? () => _submitOrder(currentLtp) : null,
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : Text(
                      '${_orderType == OrderType.buy ? "BUY" : "SELL"} ${stock.symbol}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
