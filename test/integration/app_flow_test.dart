import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_pulse/features/stocks/data/stock_master_repository.dart';
import 'package:trade_pulse/features/trading/data/trading_repository.dart';
import '../unit/trading_repository_test.dart';

void main() {
  group('Full Application End-to-End Trading Lifecycle Integration Test', () {
    late MockHiveStorageService mockStorage;
    late TradingRepository tradingRepo;
    late StockMasterRepository stockRepo;

    setUp(() {
      mockStorage = MockHiveStorageService();
      tradingRepo = TradingRepository(mockStorage);
      stockRepo = StockMasterRepository();
    });

    test('Complete E2E Lifecycle: Launch -> Buy Stock -> Holding Created -> P&L Updates -> Partial Sell -> Full Sell -> Holding Removed', () async {
      // 1. Initial State Verification
      final initialBalance = tradingRepo.getWalletBalance();
      expect(initialBalance, equals(Decimal.parse('100000.00')));
      expect(tradingRepo.getHoldings(), isEmpty);
      expect(tradingRepo.getOrderHistory(), isEmpty);

      final reliance = stockRepo.getStockById('RELIANCE')!;
      expect(reliance.id, equals('RELIANCE'));

      // 2. Execute Buy Order (10 shares @ ₹2450 = ₹24,500)
      final buyResult = await tradingRepo.executeBuyOrder(
        stock: reliance,
        quantity: 10,
        executionPrice: reliance.currentLtp,
      );

      expect(buyResult.success, isTrue);
      expect(buyResult.order, isNotNull);

      // 3. Verify Wallet Balance Deduction
      final balanceAfterBuy = tradingRepo.getWalletBalance();
      expect(balanceAfterBuy, equals(Decimal.parse('75500.00')));

      // 4. Verify Holdings Creation
      var holding = tradingRepo.getHoldingForStock('RELIANCE');
      expect(holding, isNotNull);
      expect(holding!.quantity, equals(10));
      expect(holding.averageCost, equals(Decimal.parse('2450.00')));

      // 5. Verify Live P&L Calculation with Price Increase
      final higherLtp = Decimal.parse('2600.00');
      final currentMarketValue = holding.getCurrentValue(higherLtp);
      final pnl = holding.getPnl(higherLtp);

      expect(currentMarketValue, equals(Decimal.parse('26000.00')));
      expect(pnl, equals(Decimal.parse('1500.00')));

      // 6. Execute Partial Sell Order (4 shares @ ₹2600 = ₹10,400 proceeds)
      final partialSellResult = await tradingRepo.executeSellOrder(
        stock: reliance,
        quantity: 4,
        executionPrice: higherLtp,
      );

      expect(partialSellResult.success, isTrue);

      // Balance: 75,500 + 10,400 = 85,900
      final balanceAfterPartialSell = tradingRepo.getWalletBalance();
      expect(balanceAfterPartialSell, equals(Decimal.parse('85900.00')));

      // Remaining Holding: 6 shares
      holding = tradingRepo.getHoldingForStock('RELIANCE');
      expect(holding!.quantity, equals(6));

      // 7. Execute Complete Sell Order (6 remaining shares @ ₹2600 = ₹15,600 proceeds)
      final fullSellResult = await tradingRepo.executeSellOrder(
        stock: reliance,
        quantity: 6,
        executionPrice: higherLtp,
      );

      expect(fullSellResult.success, isTrue);

      // Balance: 85,900 + 15,600 = 101,500 (Net Profit ₹1,500!)
      final finalBalance = tradingRepo.getWalletBalance();
      expect(finalBalance, equals(Decimal.parse('101500.00')));

      // 8. Verify Holding Disappears
      holding = tradingRepo.getHoldingForStock('RELIANCE');
      expect(holding, isNull);

      // 9. Verify Order History
      final orders = tradingRepo.getOrderHistory();
      expect(orders.length, equals(3));
    });
  });
}
