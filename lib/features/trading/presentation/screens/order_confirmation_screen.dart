import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:trade_pulse/app/constants/app_colors.dart';
import 'package:trade_pulse/core/utils/decimal_extensions.dart';
import 'package:trade_pulse/features/orders/domain/order_entity.dart';

class OrderConfirmationScreen extends StatelessWidget {
  final OrderEntity order;

  const OrderConfirmationScreen({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final isBuy = order.type == OrderType.buy;
    final typeColor = isBuy ? AppColors.positive : AppColors.negative;
    final dateFormat = DateFormat('dd MMM yyyy, hh:mm:ss a');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Order Confirmation'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 10),
            // Success Icon Animation / Graphic
            Container(
              padding: const EdgeInsets.all(20),
              decoration: const BoxDecoration(
                color: AppColors.positiveLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle,
                size: 64,
                color: AppColors.positive,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Order Executed Successfully!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.darkTextPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Order ID: ${order.orderId}',
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.darkTextSecondary,
              ),
            ),
            const SizedBox(height: 24),

            // Order Details Summary Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _buildRow('Stock Symbol', order.stockSymbol, isBold: true),
                    const Divider(height: 24),
                    _buildRow(
                      'Order Type',
                      order.type.name.toUpperCase(),
                      valueColor: typeColor,
                      isBold: true,
                    ),
                    const Divider(height: 24),
                    _buildRow('Executed Quantity', '${order.quantity} shares'),
                    const Divider(height: 24),
                    _buildRow('Execution Price', order.price.toCurrency()),
                    const Divider(height: 24),
                    _buildRow(
                      'Total Order Value',
                      order.totalValue.toCurrency(),
                      valueColor: typeColor,
                      isBold: true,
                    ),
                    const Divider(height: 24),
                    _buildRow('Execution Status', order.status.name.toUpperCase(),
                        valueColor: AppColors.positive),
                    const Divider(height: 24),
                    _buildRow('Timestamp', dateFormat.format(order.timestamp)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Navigation CTA Buttons
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () {
                context.go('/holdings');
              },
              child: const Text('View Portfolio Holdings'),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
              onPressed: () {
                context.go('/market');
              },
              child: const Text('Back to Live Market'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value,
      {Color? valueColor, bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.darkTextSecondary,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: valueColor ?? AppColors.darkTextPrimary,
            fontSize: 14,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
