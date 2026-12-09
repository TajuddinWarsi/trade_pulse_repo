import 'dart:convert';
import 'package:decimal/decimal.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../features/holdings/domain/holding.dart';
import '../../features/orders/domain/order_entity.dart';
import '../../features/watchlist/domain/watchlist.dart';

class HiveStorageService {
  static const String watchlistsBoxName = 'watchlists';
  static const String walletBoxName = 'wallet';
  static const String holdingsBoxName = 'holdings';
  static const String ordersBoxName = 'orders';

  static const String walletBalanceKey = 'balance';

  late Box<String> _watchlistsBox;
  late Box<String> _walletBox;
  late Box<String> _holdingsBox;
  late Box<String> _ordersBox;

  Future<void> init() async {
    await Hive.initFlutter();
    _watchlistsBox = await Hive.openBox<String>(watchlistsBoxName);
    _walletBox = await Hive.openBox<String>(walletBoxName);
    _holdingsBox = await Hive.openBox<String>(holdingsBoxName);
    _ordersBox = await Hive.openBox<String>(ordersBoxName);

    await _seedDefaultsIfEmpty();
  }

  Future<void> _seedDefaultsIfEmpty() async {
    // Seed default watchlist if empty
    if (_watchlistsBox.isEmpty) {
      final defaultWatchlist = Watchlist(
        id: 'default_wl',
        name: 'My Watchlist',
        stockIds: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'SBIN'],
      );
      await saveWatchlist(defaultWatchlist);
    }

    // Seed initial wallet balance if empty (₹1,00,000.00)
    if (_walletBox.isEmpty) {
      await saveWalletBalance(Decimal.parse('100000.00'));
    }
  }

  // --- Watchlists Storage ---
  List<Watchlist> getWatchlists() {
    return _watchlistsBox.values.map((e) {
      final jsonMap = jsonDecode(e) as Map<String, dynamic>;
      return Watchlist.fromJson(jsonMap);
    }).toList();
  }

  Future<void> saveWatchlist(Watchlist watchlist) async {
    final jsonStr = jsonEncode(watchlist.toJson());
    await _watchlistsBox.put(watchlist.id, jsonStr);
  }

  Future<void> deleteWatchlist(String id) async {
    await _watchlistsBox.delete(id);
  }

  Future<void> saveAllWatchlists(List<Watchlist> watchlists) async {
    await _watchlistsBox.clear();
    for (final wl in watchlists) {
      await saveWatchlist(wl);
    }
  }

  // --- Wallet Storage ---
  Decimal getWalletBalance() {
    final raw = _walletBox.get(walletBalanceKey);
    if (raw == null) return Decimal.parse('100000.00');
    return Decimal.parse(raw);
  }

  Future<void> saveWalletBalance(Decimal balance) async {
    await _walletBox.put(walletBalanceKey, balance.toString());
  }

  // --- Holdings Storage ---
  List<Holding> getHoldings() {
    return _holdingsBox.values.map((e) {
      final jsonMap = jsonDecode(e) as Map<String, dynamic>;
      return Holding.fromJson(jsonMap);
    }).toList();
  }

  Future<void> saveHolding(Holding holding) async {
    final jsonStr = jsonEncode(holding.toJson());
    await _holdingsBox.put(holding.stockId, jsonStr);
  }

  Future<void> deleteHolding(String stockId) async {
    await _holdingsBox.delete(stockId);
  }

  // --- Orders Storage ---
  List<OrderEntity> getOrders() {
    final list = _ordersBox.values.map((e) {
      final jsonMap = jsonDecode(e) as Map<String, dynamic>;
      return OrderEntity.fromJson(jsonMap);
    }).toList();

    // Sort newest first
    list.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return list;
  }

  Future<void> saveOrder(OrderEntity order) async {
    final jsonStr = jsonEncode(order.toJson());
    await _ordersBox.put(order.orderId, jsonStr);
  }

  Future<void> clearAll() async {
    await _watchlistsBox.clear();
    await _walletBox.clear();
    await _holdingsBox.clear();
    await _ordersBox.clear();
    await _seedDefaultsIfEmpty();
  }
}
