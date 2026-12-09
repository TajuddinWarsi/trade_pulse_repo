import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_pulse/core/utils/decimal_extensions.dart';
import 'package:trade_pulse/features/holdings/domain/holding.dart';

void main() {
  group('Financial Calculations & Decimal Extensions', () {
    test('Decimal currency formatting', () {
      final val1 = Decimal.parse('2450.50');
      expect(val1.toCurrency(), equals('₹2,450.50'));

      final val2 = Decimal.parse('100000.00');
      expect(val2.toCurrency(), equals('₹1,00,000.00'));
    });

    test('Decimal signed currency formatting', () {
      final pos = Decimal.parse('15.50');
      expect(pos.toSignedCurrency(), equals('+₹15.50'));

      final neg = Decimal.parse('-8.20');
      expect(neg.toSignedCurrency(), equals('-₹8.20'));
    });

    test('Decimal percentage formatting', () {
      final posPct = Decimal.parse('1.25');
      expect(posPct.toSignedPercentage(), equals('+1.25%'));

      final negPct = Decimal.parse('-0.65');
      expect(negPct.toSignedPercentage(), equals('-0.65%'));
    });

    test('Holding Invested Value, Current Value, and P&L calculations', () {
      final holding = Holding(
        stockId: 'RELIANCE',
        quantity: 10,
        averageCost: Decimal.parse('2400.00'),
      );

      final currentLtp = Decimal.parse('2500.00');

      expect(holding.getInvestedValue(), equals(Decimal.parse('24000.00')));
      expect(holding.getCurrentValue(currentLtp), equals(Decimal.parse('25000.00')));
      expect(holding.getPnl(currentLtp), equals(Decimal.parse('1000.00')));

      final pnlPercent = holding.getPnlPercentage(currentLtp);
      // (1000 / 24000) * 100 = 4.1667%
      expect(pnlPercent.toDouble(), closeTo(4.1667, 0.01));
    });

    test('Weighted Average Purchase Cost Calculation', () {
      // First buy: 10 shares @ ₹2400 = ₹24,000
      // Second buy: 5 shares @ ₹2700 = ₹13,500
      // Total cost = ₹37,500 for 15 shares
      // Expected new avg cost = 37500 / 15 = ₹2500.00
      const existingQty = 10;
      final existingAvgCost = Decimal.parse('2400.00');
      const newQty = 5;
      final newPrice = Decimal.parse('2700.00');

      final existingTotalCost = Decimal.fromInt(existingQty) * existingAvgCost;
      final newTotalCost = Decimal.fromInt(newQty) * newPrice;
      final combinedCost = existingTotalCost + newTotalCost;
      final totalQtyDecimal = Decimal.fromInt(existingQty + newQty);

      final newAvgDouble = combinedCost.toDouble() / totalQtyDecimal.toDouble();
      final newAverageCost = Decimal.parse(newAvgDouble.toStringAsFixed(2));

      expect(newAverageCost, equals(Decimal.parse('2500.00')));
    });
  });
}
