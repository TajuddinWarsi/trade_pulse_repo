import 'package:flutter_test/flutter_test.dart';
import 'package:trade_pulse/features/watchlist/data/watchlist_repository.dart';
import 'package:trade_pulse/features/watchlist/domain/watchlist.dart';
import 'package:trade_pulse/features/watchlist/presentation/providers/watchlist_notifier.dart';

class MockWatchlistRepository implements WatchlistRepository {
  final List<Watchlist> _storage = [
    const Watchlist(
      id: 'wl1',
      name: 'Default',
      stockIds: ['RELIANCE', 'TCS'],
    ),
  ];

  @override
  List<Watchlist> getWatchlists() => List.from(_storage);

  @override
  Future<void> saveWatchlist(Watchlist watchlist) async {
    final idx = _storage.indexWhere((w) => w.id == watchlist.id);
    if (idx >= 0) {
      _storage[idx] = watchlist;
    } else {
      _storage.add(watchlist);
    }
  }

  @override
  Future<void> deleteWatchlist(String id) async {
    _storage.removeWhere((w) => w.id == id);
  }

  @override
  Future<void> saveAllWatchlists(List<Watchlist> watchlists) async {
    _storage.clear();
    _storage.addAll(watchlists);
  }
}

void main() {
  group('WatchlistNotifier Unit Tests', () {
    late MockWatchlistRepository repository;
    late WatchlistNotifier notifier;

    setUp(() {
      repository = MockWatchlistRepository();
      notifier = WatchlistNotifier(repository);
    });

    test('Initializes with watchlists from repository', () {
      expect(notifier.state.watchlists.length, equals(1));
      expect(notifier.state.activeWatchlist?.name, equals('Default'));
    });

    test('Creates new watchlist', () async {
      await notifier.createWatchlist('Tech Stocks');
      expect(notifier.state.watchlists.length, equals(2));
      expect(notifier.state.activeWatchlist?.name, equals('Tech Stocks'));
    });

    test('Prevents duplicate stock addition in active watchlist', () async {
      final success1 = await notifier.addStockToActiveWatchlist('INFY');
      expect(success1, isTrue);

      final success2 = await notifier.addStockToActiveWatchlist('INFY');
      expect(success2, isFalse);
    });

    test('Reorders stock list correctly', () async {
      await notifier.addStockToActiveWatchlist('INFY');
      // Stock IDs now: ['RELIANCE', 'TCS', 'INFY']
      await notifier.reorderActiveWatchlistStocks(0, 3);
      // Expected stock IDs: ['TCS', 'INFY', 'RELIANCE']
      expect(notifier.state.activeWatchlist?.stockIds.last, equals('RELIANCE'));
    });

    test('Removes stock from active watchlist', () async {
      await notifier.removeStockFromActiveWatchlist('RELIANCE');
      expect(notifier.state.activeWatchlist?.stockIds.contains('RELIANCE'), isFalse);
    });
  });
}
