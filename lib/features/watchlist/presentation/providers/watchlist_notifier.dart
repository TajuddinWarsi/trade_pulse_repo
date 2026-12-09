import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:trade_pulse/core/storage/hive_storage_service.dart';
import 'package:trade_pulse/features/watchlist/data/watchlist_repository.dart';
import 'package:trade_pulse/features/watchlist/domain/watchlist.dart';
import 'package:uuid/uuid.dart';

final storageServiceProvider = Provider<HiveStorageService>((ref) {
  return HiveStorageService();
});

final watchlistRepositoryProvider = Provider<WatchlistRepository>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return WatchlistRepository(storage);
});

class WatchlistState {
  final List<Watchlist> watchlists;
  final String activeWatchlistId;

  const WatchlistState({
    required this.watchlists,
    required this.activeWatchlistId,
  });

  Watchlist? get activeWatchlist {
    if (watchlists.isEmpty) return null;
    try {
      return watchlists.firstWhere((w) => w.id == activeWatchlistId);
    } catch (_) {
      return watchlists.first;
    }
  }

  WatchlistState copyWith({
    List<Watchlist>? watchlists,
    String? activeWatchlistId,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      activeWatchlistId: activeWatchlistId ?? this.activeWatchlistId,
    );
  }
}

class WatchlistNotifier extends StateNotifier<WatchlistState> {
  final WatchlistRepository _repository;
  final _uuid = const Uuid();

  WatchlistNotifier(this._repository)
      : super(const WatchlistState(watchlists: [], activeWatchlistId: '')) {
    _loadWatchlists();
  }

  void _loadWatchlists() {
    final loaded = _repository.getWatchlists();
    if (loaded.isEmpty) {
      final defaultWl = Watchlist(
        id: 'default_wl',
        name: 'My Watchlist',
        stockIds: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'SBIN'],
      );
      _repository.saveWatchlist(defaultWl);
      state = WatchlistState(
        watchlists: [defaultWl],
        activeWatchlistId: defaultWl.id,
      );
    } else {
      state = WatchlistState(
        watchlists: loaded,
        activeWatchlistId: loaded.first.id,
      );
    }
  }

  void selectWatchlist(String id) {
    if (state.watchlists.any((w) => w.id == id)) {
      state = state.copyWith(activeWatchlistId: id);
    }
  }

  Future<void> createWatchlist(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;

    final newWl = Watchlist(
      id: _uuid.v4(),
      name: trimmed,
      stockIds: [],
    );

    final updated = [...state.watchlists, newWl];
    state = state.copyWith(
      watchlists: updated,
      activeWatchlistId: newWl.id,
    );
    await _repository.saveWatchlist(newWl);
  }

  Future<void> renameWatchlist(String id, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) return;

    final updated = state.watchlists.map((wl) {
      if (wl.id == id) {
        return wl.copyWith(name: trimmed);
      }
      return wl;
    }).toList();

    state = state.copyWith(watchlists: updated);
    final target = updated.firstWhere((w) => w.id == id);
    await _repository.saveWatchlist(target);
  }

  Future<void> deleteWatchlist(String id) async {
    if (state.watchlists.length <= 1) {
      // Keep at least one default watchlist
      return;
    }

    final updated = state.watchlists.where((wl) => wl.id != id).toList();
    var nextActiveId = state.activeWatchlistId;
    if (state.activeWatchlistId == id) {
      nextActiveId = updated.first.id;
    }

    state = state.copyWith(
      watchlists: updated,
      activeWatchlistId: nextActiveId,
    );

    await _repository.deleteWatchlist(id);
  }

  Future<bool> addStockToActiveWatchlist(String stockId) async {
    final active = state.activeWatchlist;
    if (active == null) return false;

    if (active.stockIds.contains(stockId)) {
      return false; // Duplicate
    }

    final updatedStockIds = [...active.stockIds, stockId];
    final updatedWl = active.copyWith(stockIds: updatedStockIds);

    final updatedList = state.watchlists.map((w) {
      return w.id == active.id ? updatedWl : w;
    }).toList();

    state = state.copyWith(watchlists: updatedList);
    await _repository.saveWatchlist(updatedWl);
    return true;
  }

  Future<void> removeStockFromActiveWatchlist(String stockId) async {
    final active = state.activeWatchlist;
    if (active == null) return;

    final updatedStockIds = active.stockIds.where((id) => id != stockId).toList();
    final updatedWl = active.copyWith(stockIds: updatedStockIds);

    final updatedList = state.watchlists.map((w) {
      return w.id == active.id ? updatedWl : w;
    }).toList();

    state = state.copyWith(watchlists: updatedList);
    await _repository.saveWatchlist(updatedWl);
  }

  Future<void> reorderActiveWatchlistStocks(int oldIndex, int newIndex) async {
    final active = state.activeWatchlist;
    if (active == null) return;

    final list = List<String>.from(active.stockIds);
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    if (oldIndex < 0 || oldIndex >= list.length || newIndex < 0 || newIndex >= list.length) {
      return;
    }

    final item = list.removeAt(oldIndex);
    list.insert(newIndex, item);

    final updatedWl = active.copyWith(stockIds: list);
    final updatedList = state.watchlists.map((w) {
      return w.id == active.id ? updatedWl : w;
    }).toList();

    state = state.copyWith(watchlists: updatedList);
    await _repository.saveWatchlist(updatedWl);
  }
}

final watchlistProvider =
    StateNotifierProvider<WatchlistNotifier, WatchlistState>((ref) {
  final repo = ref.watch(watchlistRepositoryProvider);
  return WatchlistNotifier(repo);
});
