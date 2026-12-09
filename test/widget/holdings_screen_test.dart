import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_pulse/features/holdings/presentation/screens/holdings_screen.dart';
import 'package:trade_pulse/features/market/presentation/providers/market_providers.dart';
import 'package:trade_pulse/features/stocks/data/stock_master_repository.dart';
import 'package:trade_pulse/features/trading/data/trading_repository.dart';
import 'package:trade_pulse/features/trading/presentation/providers/trading_providers.dart';

import '../unit/trading_repository_test.dart';

void main() {
  testWidgets('HoldingsScreen shows empty state when portfolio is empty',
      (WidgetTester tester) async {
    final mockStorage = MockHiveStorageService();
    final repo = TradingRepository(mockStorage);
    final stockRepo = StockMasterRepository();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          tradingRepositoryProvider.overrideWithValue(repo),
          stockMasterRepositoryProvider.overrideWithValue(stockRepo),
        ],
        child: const MaterialApp(
          home: HoldingsScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Portfolio Holdings'), findsOneWidget);
    expect(find.text('No holdings in your portfolio'), findsOneWidget);
    expect(find.text('Explore Live Market'), findsOneWidget);
  });
}
