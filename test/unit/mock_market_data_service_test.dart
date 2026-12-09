import 'package:flutter_test/flutter_test.dart';
import 'package:trade_pulse/features/market/data/mock_market_data_service.dart';
import 'package:trade_pulse/features/stocks/data/stock_master_repository.dart';

void main() {
  group('MockMarketDataService', () {
    late StockMasterRepository stockRepo;
    late MockMarketDataService service;

    setUp(() {
      stockRepo = StockMasterRepository();
      service = MockMarketDataService(stockMasterRepository: stockRepo);
    });

    tearDown(() {
      service.dispose();
    });

    test('Initializes with all 10 master stocks', () {
      final prices = service.currentPrices;
      expect(prices.length, equals(10));
      expect(prices.containsKey('RELIANCE'), isTrue);
      expect(prices.containsKey('TCS'), isTrue);
      expect(prices.containsKey('AXISBANK'), isTrue);
    });

    test('Starts and stops price stream tick generation', () async {
      expect(service.isRunning, isFalse);
      service.start();
      expect(service.isRunning, isTrue);

      final nextTick = await service.priceStream.first;
      expect(nextTick.id, isNotNull);
      expect(nextTick.currentLtp, isNotNull);

      service.stop();
      expect(service.isRunning, isFalse);
    });

    test('Stress test mode toggling works correctly', () {
      expect(service.isStressTestMode, isFalse);
      service.setStressTestMode(true);
      expect(service.isStressTestMode, isTrue);
      service.setStressTestMode(false);
      expect(service.isStressTestMode, isFalse);
    });
  });
}
