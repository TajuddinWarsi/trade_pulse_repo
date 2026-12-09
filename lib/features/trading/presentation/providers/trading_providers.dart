import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_pulse/features/holdings/domain/holding.dart';
import 'package:trade_pulse/features/orders/domain/order_entity.dart';
import 'package:trade_pulse/features/trading/data/trading_repository.dart';
import 'package:trade_pulse/features/watchlist/presentation/providers/watchlist_notifier.dart';

final tradingRepositoryProvider = Provider<TradingRepository>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return TradingRepository(storage);
});

// --- Wallet Provider ---
class WalletNotifier extends StateNotifier<Decimal> {
  final TradingRepository _repository;

  WalletNotifier(this._repository) : super(_repository.getWalletBalance());

  void refresh() {
    state = _repository.getWalletBalance();
  }
}

final walletProvider = StateNotifierProvider<WalletNotifier, Decimal>((ref) {
  final repo = ref.watch(tradingRepositoryProvider);
  return WalletNotifier(repo);
});

// --- Orders History Provider ---
class OrdersNotifier extends StateNotifier<List<OrderEntity>> {
  final TradingRepository _repository;

  OrdersNotifier(this._repository) : super(_repository.getOrderHistory());

  void refresh() {
    state = _repository.getOrderHistory();
  }
}

final ordersProvider = StateNotifierProvider<OrdersNotifier, List<OrderEntity>>((ref) {
  final repo = ref.watch(tradingRepositoryProvider);
  return OrdersNotifier(repo);
});

// --- Holdings State Provider ---
class HoldingsNotifier extends StateNotifier<List<Holding>> {
  final TradingRepository _repository;

  HoldingsNotifier(this._repository) : super(_repository.getHoldings());

  void refresh() {
    state = _repository.getHoldings();
  }
}

final holdingsProvider = StateNotifierProvider<HoldingsNotifier, List<Holding>>((ref) {
  final repo = ref.watch(tradingRepositoryProvider);
  return HoldingsNotifier(repo);
});
