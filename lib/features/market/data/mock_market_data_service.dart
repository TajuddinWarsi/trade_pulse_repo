import 'dart:async';
import 'dart:math';
import 'package:decimal/decimal.dart';
import '../../stocks/data/stock_master_repository.dart';
import '../../stocks/domain/stock.dart';

class StockPriceTick {
  final String stockId;
  final Decimal newPrice;
  final PriceDirection direction;
  final DateTime timestamp;

  StockPriceTick({
    required this.stockId,
    required this.newPrice,
    required this.direction,
    required this.timestamp,
  });
}

class MockMarketDataService {
  final StockMasterRepository _stockMasterRepository;
  final Random _random = Random();

  final Map<String, Stock> _currentPrices = {};
  final StreamController<Stock> _priceStreamController = StreamController<Stock>.broadcast();

  Timer? _tickTimer;
  bool _isStressTestMode = false;
  bool _isRunning = false;

  MockMarketDataService({StockMasterRepository? stockMasterRepository})
      : _stockMasterRepository = stockMasterRepository ?? StockMasterRepository() {
    _initPrices();
  }

  void _initPrices() {
    final stocks = _stockMasterRepository.getAllStocks();
    for (final stock in stocks) {
      _currentPrices[stock.id] = stock;
    }
  }

  Map<String, Stock> get currentPrices => Map.unmodifiable(_currentPrices);

  Stream<Stock> get priceStream => _priceStreamController.stream;

  bool get isRunning => _isRunning;
  bool get isStressTestMode => _isStressTestMode;

  void start() {
    if (_isRunning) return;
    _isRunning = true;
    _scheduleTicks();
  }

  void stop() {
    _tickTimer?.cancel();
    _tickTimer = null;
    _isRunning = false;
  }

  void setStressTestMode(bool enable) {
    if (_isStressTestMode == enable) return;
    _isStressTestMode = enable;
    if (_isRunning) {
      stop();
      start();
    }
  }

  void _scheduleTicks() {
    // Normal mode: tick every 400ms (updates 1-2 random stocks per tick)
    // Stress test mode: tick every 20ms (50 ticks per second, updates random stocks per tick)
    final intervalMs = _isStressTestMode ? 20 : 400;
    _tickTimer = Timer.periodic(Duration(milliseconds: intervalMs), (_) {
      _generateTick();
    });
  }

  void _generateTick() {
    if (_currentPrices.isEmpty) return;

    // Pick 1 to 3 random stocks to update per tick
    final stockIds = _currentPrices.keys.toList();
    final countToUpdate = _isStressTestMode ? (_random.nextInt(3) + 1) : 1;

    for (int i = 0; i < countToUpdate; i++) {
      final targetId = stockIds[_random.nextInt(stockIds.length)];
      final currentStock = _currentPrices[targetId];
      if (currentStock == null) continue;

      // Calculate realistic price variation: -0.8% to +0.8%
      final changePercent = (_random.nextDouble() * 1.6 - 0.8) / 100;
      final currentPriceDouble = currentStock.currentLtp.toDouble();
      var newPriceDouble = currentPriceDouble * (1 + changePercent);

      // Keep price positive and within +/- 20% of initial price
      final minPrice = currentStock.initialPrice.toDouble() * 0.8;
      final maxPrice = currentStock.initialPrice.toDouble() * 1.2;
      newPriceDouble = newPriceDouble.clamp(minPrice, maxPrice);

      final newPriceFormatted = double.parse(newPriceDouble.toStringAsFixed(2));
      final newPriceDecimal = Decimal.parse(newPriceFormatted.toStringAsFixed(2));

      PriceDirection direction = PriceDirection.unchanged;
      if (newPriceDecimal > currentStock.currentLtp) {
        direction = PriceDirection.up;
      } else if (newPriceDecimal < currentStock.currentLtp) {
        direction = PriceDirection.down;
      }

      final updatedStock = currentStock.copyWith(
        currentLtp: newPriceDecimal,
        lastDirection: direction,
      );

      _currentPrices[targetId] = updatedStock;
      if (!_priceStreamController.isClosed) {
        _priceStreamController.add(updatedStock);
      }
    }
  }

  void dispose() {
    stop();
    _priceStreamController.close();
  }
}
