import 'package:trade_pulse/core/storage/hive_storage_service.dart';
import 'package:trade_pulse/features/watchlist/domain/watchlist.dart';

class WatchlistRepository {
  final HiveStorageService _storageService;

  WatchlistRepository(this._storageService);

  List<Watchlist> getWatchlists() {
    return _storageService.getWatchlists();
  }

  Future<void> saveWatchlist(Watchlist watchlist) async {
    await _storageService.saveWatchlist(watchlist);
  }

  Future<void> deleteWatchlist(String id) async {
    await _storageService.deleteWatchlist(id);
  }

  Future<void> saveAllWatchlists(List<Watchlist> watchlists) async {
    await _storageService.saveAllWatchlists(watchlists);
  }
}
