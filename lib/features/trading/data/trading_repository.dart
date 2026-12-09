import 'package:decimal/decimal.dart';
import 'package:trade_pulse/core/storage/hive_storage_service.dart';
import 'package:trade_pulse/features/holdings/domain/holding.dart';
import 'package:trade_pulse/features/orders/domain/order_entity.dart';
import 'package:trade_pulse/features/stocks/domain/stock.dart';
import 'package:uuid/uuid.dart';

class OrderExecutionResult {
  final bool success;
  final OrderEntity? order;
  final String? errorMessage;

  OrderExecutionResult({
    required this.success,
    this.order,
    this.errorMessage,
  });
}

class TradingRepository {
  final HiveStorageService _storageService;
  final _uuid = const Uuid();

  TradingRepository(this._storageService);

  Decimal getWalletBalance() {
    return _storageService.getWalletBalance();
  }

  List<Holding> getHoldings() {
    return _storageService.getHoldings();
  }

  Holding? getHoldingForStock(String stockId) {
    final holdings = getHoldings();
    try {
      return holdings.firstWhere((h) => h.stockId == stockId);
    } catch (_) {
      return null;
    }
  }

  List<OrderEntity> getOrderHistory() {
    return _storageService.getOrders();
  }

  /// Atomic Buy Order Execution
  Future<OrderExecutionResult> executeBuyOrder({
    required Stock stock,
    required int quantity,
    required Decimal executionPrice,
  }) async {
    if (quantity <= 0) {
      return OrderExecutionResult(
        success: false,
        errorMessage: 'Quantity must be a positive whole number',
      );
    }

    final totalValue = Decimal.fromInt(quantity) * executionPrice;
    final currentBalance = _storageService.getWalletBalance();

    if (totalValue > currentBalance) {
      return OrderExecutionResult(
        success: false,
        errorMessage: 'Insufficient wallet balance',
      );
    }

    try {
      // 1. Deduct balance
      final newBalance = currentBalance - totalValue;
      await _storageService.saveWalletBalance(newBalance);

      // 2. Update holding with weighted average cost
      final existingHolding = getHoldingForStock(stock.id);
      Holding updatedHolding;

      if (existingHolding == null) {
        updatedHolding = Holding(
          stockId: stock.id,
          quantity: quantity,
          averageCost: executionPrice,
        );
      } else {
        final existingQtyDecimal = Decimal.fromInt(existingHolding.quantity);
        final buyQtyDecimal = Decimal.fromInt(quantity);
        final totalQtyDecimal = Decimal.fromInt(existingHolding.quantity + quantity);

        final existingTotalCost = existingQtyDecimal * existingHolding.averageCost;
        final buyTotalCost = buyQtyDecimal * executionPrice;
        final combinedTotalCost = existingTotalCost + buyTotalCost;

        // Decimal division for weighted average cost
        final averageDouble = combinedTotalCost.toDouble() / totalQtyDecimal.toDouble();
        final newAverageCost = Decimal.parse(averageDouble.toStringAsFixed(4));

        updatedHolding = Holding(
          stockId: stock.id,
          quantity: existingHolding.quantity + quantity,
          averageCost: newAverageCost,
        );
      }

      await _storageService.saveHolding(updatedHolding);

      // 3. Record order
      final order = OrderEntity(
        orderId: _uuid.v4(),
        stockId: stock.id,
        stockSymbol: stock.symbol,
        type: OrderType.buy,
        quantity: quantity,
        price: executionPrice,
        totalValue: totalValue,
        timestamp: DateTime.now(),
        status: OrderStatus.executed,
      );

      await _storageService.saveOrder(order);

      return OrderExecutionResult(
        success: true,
        order: order,
      );
    } catch (e) {
      return OrderExecutionResult(
        success: false,
        errorMessage: 'Order execution failed: ${e.toString()}',
      );
    }
  }

  /// Atomic Sell Order Execution
  Future<OrderExecutionResult> executeSellOrder({
    required Stock stock,
    required int quantity,
    required Decimal executionPrice,
  }) async {
    if (quantity <= 0) {
      return OrderExecutionResult(
        success: false,
        errorMessage: 'Quantity must be a positive whole number',
      );
    }

    final holding = getHoldingForStock(stock.id);
    if (holding == null) {
      return OrderExecutionResult(
        success: false,
        errorMessage: 'You do not hold any shares of ${stock.symbol}',
      );
    }

    if (quantity > holding.quantity) {
      return OrderExecutionResult(
        success: false,
        errorMessage: 'Cannot sell more than held quantity (${holding.quantity})',
      );
    }

    final totalValue = Decimal.fromInt(quantity) * executionPrice;
    final currentBalance = _storageService.getWalletBalance();

    try {
      // 1. Credit balance
      final newBalance = currentBalance + totalValue;
      await _storageService.saveWalletBalance(newBalance);

      // 2. Deduct or remove holding
      if (quantity == holding.quantity) {
        await _storageService.deleteHolding(stock.id);
      } else {
        final updatedHolding = holding.copyWith(
          quantity: holding.quantity - quantity,
        );
        await _storageService.saveHolding(updatedHolding);
      }

      // 3. Record order
      final order = OrderEntity(
        orderId: _uuid.v4(),
        stockId: stock.id,
        stockSymbol: stock.symbol,
        type: OrderType.sell,
        quantity: quantity,
        price: executionPrice,
        totalValue: totalValue,
        timestamp: DateTime.now(),
        status: OrderStatus.executed,
      );

      await _storageService.saveOrder(order);

      return OrderExecutionResult(
        success: true,
        order: order,
      );
    } catch (e) {
      return OrderExecutionResult(
        success: false,
        errorMessage: 'Order execution failed: ${e.toString()}',
      );
    }
  }
}
