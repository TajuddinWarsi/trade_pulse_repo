import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_pulse/features/market/data/mock_market_data_service.dart';
import 'package:trade_pulse/features/stocks/data/stock_master_repository.dart';
import 'package:trade_pulse/features/stocks/domain/stock.dart';

final stockMasterRepositoryProvider = Provider<StockMasterRepository>((ref) {
  return StockMasterRepository();
});

final marketDataServiceProvider = Provider<MockMarketDataService>((ref) {
  final repository = ref.watch(stockMasterRepositoryProvider);
  final service = MockMarketDataService(stockMasterRepository: repository);
  service.start();
  ref.onDispose(() {
    service.dispose();
  });
  return service;
});

class MarketFeedNotifier extends StateNotifier<Map<String, Stock>> {
  final MockMarketDataService _marketDataService;
  StreamSubscription<Stock>? _subscription;

  MarketFeedNotifier(this._marketDataService) : super(_marketDataService.currentPrices) {
    _listen();
  }

  void _listen() {
    _subscription = _marketDataService.priceStream.listen((updatedStock) {
      state = {
        ...state,
        updatedStock.id: updatedStock,
      };
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

final marketFeedProvider = StateNotifierProvider<MarketFeedNotifier, Map<String, Stock>>((ref) {
  final service = ref.watch(marketDataServiceProvider);
  return MarketFeedNotifier(service);
});

final stockPriceProvider = Provider.family<Stock?, String>((ref, stockId) {
  final stocksMap = ref.watch(marketFeedProvider);
  return stocksMap[stockId];
});

final stressTestModeProvider = StateNotifierProvider<StressTestNotifier, bool>((ref) {
  final service = ref.watch(marketDataServiceProvider);
  return StressTestNotifier(service);
});

class StressTestNotifier extends StateNotifier<bool> {
  final MockMarketDataService _service;

  StressTestNotifier(this._service) : super(_service.isStressTestMode);

  void toggle() {
    final next = !state;
    _service.setStressTestMode(next);
    state = next;
  }

  void setMode(bool enable) {
    _service.setStressTestMode(enable);
    state = enable;
  }
}
