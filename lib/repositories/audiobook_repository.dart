import 'package:procode_offline_audiobook_player/database/hive_service.dart';
import 'package:procode_offline_audiobook_player/shared/models/audiobook.dart';
import 'package:procode_offline_audiobook_player/shared/models/bookmark.dart';
import 'package:procode_offline_audiobook_player/shared/mock_data/mock_audiobooks.dart';

class AudiobookRepository {
  final HiveService _hiveService;

  AudiobookRepository(this._hiveService);

  // --- Audiobook CRUD APIs ---
  Future<List<Audiobook>> getAudiobooks() async {
    final records = _hiveService.getAllAudiobooks();
    
    // Seed initial mock audiobooks on very first launch
    if (records.isEmpty) {
      final seedMaps = mockAudiobooks.map((b) => b.toJson()).toList();
      await _hiveService.saveAllAudiobooks(seedMaps);
      return List.from(mockAudiobooks);
    }

    return records.map((r) => Audiobook.fromJson(r)).toList();
  }

  Future<void> saveAudiobook(Audiobook book) async {
    await _hiveService.saveAudiobook(book.id, book.toJson());
  }

  Future<void> saveAllAudiobooks(List<Audiobook> books) async {
    final list = books.map((b) => b.toJson()).toList();
    await _hiveService.saveAllAudiobooks(list);
  }

  Future<void> deleteAudiobook(String id) async {
    await _hiveService.deleteAudiobook(id);
    await _hiveService.deleteBookmarksForBook(id);
  }

  Future<void> toggleFavorite(String id) async {
    final records = _hiveService.getAllAudiobooks();
    final match = records.firstWhere((r) => r['id'] == id, orElse: () => {});
    if (match.isNotEmpty) {
      final book = Audiobook.fromJson(match);
      final updated = book.copyWith(isFavorite: !book.isFavorite);
      await saveAudiobook(updated);
    }
  }

  Future<void> savePlaybackPosition(String id, Duration position) async {
    final records = _hiveService.getAllAudiobooks();
    final match = records.firstWhere((r) => r['id'] == id, orElse: () => {});
    if (match.isNotEmpty) {
      final book = Audiobook.fromJson(match);
      final updated = book.copyWith(lastPosition: position);
      await saveAudiobook(updated);
    }
  }

  // --- Bookmarks CRUD APIs ---
  Future<List<Bookmark>> getBookmarksForBook(String bookId) async {
    final records = _hiveService.getAllBookmarks();
    return records
        .map((r) => Bookmark.fromJson(r))
        .where((m) => m.audiobookId == bookId)
        .toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  Future<void> addBookmark(Bookmark bookmark) async {
    await _hiveService.saveBookmark(bookmark.id, bookmark.toJson());
  }

  Future<void> deleteBookmark(String id) async {
    await _hiveService.deleteBookmark(id);
  }
}
