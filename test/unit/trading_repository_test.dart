import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_pulse/core/storage/hive_storage_service.dart';
import 'package:trade_pulse/features/holdings/domain/holding.dart';
import 'package:trade_pulse/features/orders/domain/order_entity.dart';
import 'package:trade_pulse/features/stocks/domain/stock.dart';
import 'package:trade_pulse/features/trading/data/trading_repository.dart';
import 'package:trade_pulse/features/watchlist/domain/watchlist.dart';

class MockHiveStorageService implements HiveStorageService {
  Decimal balance = Decimal.parse('100000.00');
  final Map<String, Holding> holdingsMap = {};
  final List<OrderEntity> ordersList = [];

  @override
  Decimal getWalletBalance() => balance;

  @override
  Future<void> saveWalletBalance(Decimal newBalance) async {
    balance = newBalance;
  }

  @override
  List<Holding> getHoldings() => holdingsMap.values.toList();

  @override
  Future<void> saveHolding(Holding holding) async {
    holdingsMap[holding.stockId] = holding;
  }

  @override
  Future<void> deleteHolding(String stockId) async {
    holdingsMap.remove(stockId);
  }

  @override
  List<OrderEntity> getOrders() => List.from(ordersList);

  @override
  Future<void> saveOrder(OrderEntity order) async {
    ordersList.insert(0, order);
  }

  @override
  Future<void> clearAll() async {}

  @override
  Future<void> deleteWatchlist(String id) async {}

  @override
  List<Watchlist> getWatchlists() => [];

  @override
  Future<void> init() async {}

  @override
  Future<void> saveAllWatchlists(List<Watchlist> watchlists) async {}

  @override
  Future<void> saveWatchlist(Watchlist watchlist) async {}
}

void main() {
  group('TradingRepository Unit Tests', () {
    late MockHiveStorageService mockStorage;
    late TradingRepository repository;

    final testStock = Stock(
      id: 'RELIANCE',
      symbol: 'RELIANCE',
      companyName: 'Reliance Industries Ltd.',
      initialPrice: Decimal.parse('2450.00'),
      previousClose: Decimal.parse('2440.00'),
      currentLtp: Decimal.parse('2450.00'),
    );

    setUp(() {
      mockStorage = MockHiveStorageService();
      repository = TradingRepository(mockStorage);
    });

    test('Buy order succeeds, deducts balance and creates holding', () async {
      final result = await repository.executeBuyOrder(
        stock: testStock,
        quantity: 10,
        executionPrice: Decimal.parse('2450.00'),
      );

      expect(result.success, isTrue);
      expect(result.order, isNotNull);
      expect(result.order?.type, equals(OrderType.buy));

      // Wallet balance deducted: 100000 - (10 * 2450) = 75500
      expect(repository.getWalletBalance(), equals(Decimal.parse('75500.00')));

      final holding = repository.getHoldingForStock('RELIANCE');
      expect(holding, isNotNull);
      expect(holding?.quantity, equals(10));
      expect(holding?.averageCost, equals(Decimal.parse('2450.00')));
    });

    test('Buy order fails on insufficient balance', () async {
      final result = await repository.executeBuyOrder(
        stock: testStock,
        quantity: 100, // 100 * 2450 = 245,000 > 100,000 balance
        executionPrice: Decimal.parse('2450.00'),
      );

      expect(result.success, isFalse);
      expect(result.errorMessage, contains('Insufficient wallet balance'));
      expect(repository.getWalletBalance(), equals(Decimal.parse('100000.00')));
    });

    test('Multiple buy orders update weighted average purchase cost correctly', () async {
      // First Buy: 10 shares @ ₹2400 = ₹24,000
      await repository.executeBuyOrder(
        stock: testStock,
        quantity: 10,
        executionPrice: Decimal.parse('2400.00'),
      );

      // Second Buy: 10 shares @ ₹2600 = ₹26,000
      await repository.executeBuyOrder(
        stock: testStock,
        quantity: 10,
        executionPrice: Decimal.parse('2600.00'),
      );

      final holding = repository.getHoldingForStock('RELIANCE');
      expect(holding?.quantity, equals(20));
      // Total cost = 50,000 for 20 shares -> Avg cost = ₹2500.00
      expect(holding?.averageCost, equals(Decimal.parse('2500.00')));
    });

    test('Sell order credits balance and reduces holding quantity', () async {
      // Buy 10 shares
      await repository.executeBuyOrder(
        stock: testStock,
        quantity: 10,
        executionPrice: Decimal.parse('2400.00'),
      );

      // Sell 4 shares @ ₹2500 = ₹10,000 credit
      final sellResult = await repository.executeSellOrder(
        stock: testStock,
        quantity: 4,
        executionPrice: Decimal.parse('2500.00'),
      );

      expect(sellResult.success, isTrue);
      // Balance: (100000 - 24000) + 10000 = 86000
      expect(repository.getWalletBalance(), equals(Decimal.parse('86000.00')));

      final holding = repository.getHoldingForStock('RELIANCE');
      expect(holding?.quantity, equals(6));
    });

    test('Selling all shares removes holding completely', () async {
      await repository.executeBuyOrder(
        stock: testStock,
        quantity: 10,
        executionPrice: Decimal.parse('2400.00'),
      );

      await repository.executeSellOrder(
        stock: testStock,
        quantity: 10,
        executionPrice: Decimal.parse('2500.00'),
      );

      final holding = repository.getHoldingForStock('RELIANCE');
      expect(holding, isNull);
    });
  });
}
