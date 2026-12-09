import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trade_pulse/features/market/presentation/providers/market_providers.dart';
import 'package:trade_pulse/features/stocks/data/stock_master_repository.dart';
import 'package:trade_pulse/features/trading/data/trading_repository.dart';
import 'package:trade_pulse/features/trading/presentation/providers/trading_providers.dart';
import 'package:trade_pulse/features/trading/presentation/screens/trading_ticket_screen.dart';

import '../unit/trading_repository_test.dart';

void main() {
  testWidgets('TradingTicketScreen renders stock details and quantity input',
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
          home: TradingTicketScreen(stockId: 'RELIANCE'),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.textContaining('RELIANCE'), findsWidgets);
    expect(find.text('BUY'), findsWidgets);
    expect(find.text('SELL'), findsWidgets);
    expect(find.text('Projected Order Value'), findsOneWidget);
  });
}
