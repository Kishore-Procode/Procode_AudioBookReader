import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/shared/models/bookmark.dart';
import 'package:procode_offline_audiobook_player/shared/providers/db_providers.dart';
import 'package:uuid/uuid.dart';

class BookmarksNotifier extends StateNotifier<List<Bookmark>> {
  final Ref _ref;
  final _uuid = const Uuid();

  BookmarksNotifier(this._ref) : super([]);

  // --- Fetch Bookmarks from Database ---
  Future<void> loadBookmarksForBook(String bookId) async {
    final repo = _ref.read(audiobookRepositoryProvider);
    final list = await repo.getBookmarksForBook(bookId);
    state = list;
  }

  List<Bookmark> getBookmarksForBook(String bookId) {
    // Return sorted in-memory filtered list
    return state.where((m) => m.audiobookId == bookId).toList()
      ..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  // --- Save Bookmark to Database ---
  Future<void> addBookmark(String bookId, Duration timestamp, String? note) async {
    final repo = _ref.read(audiobookRepositoryProvider);
    final newBookmark = Bookmark(
      id: _uuid.v4(),
      audiobookId: bookId,
      timestamp: timestamp,
      note: note,
      createdAt: DateTime.now(),
    );
    
    await repo.addBookmark(newBookmark);
    state = [...state, newBookmark]..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  // --- Edit Bookmark note ---
  Future<void> editBookmarkNote(String id, String? note) async {
    final repo = _ref.read(audiobookRepositoryProvider);
    final index = state.indexWhere((m) => m.id == id);
    if (index != -1) {
      final updated = state[index].copyWith(note: note);
      await repo.addBookmark(updated);
      
      state = state.map((m) {
        if (m.id == id) {
          return updated;
        }
        return m;
      }).toList();
    }
  }

  // --- Delete Bookmark note ---
  Future<void> deleteBookmark(String id) async {
    final repo = _ref.read(audiobookRepositoryProvider);
    await repo.deleteBookmark(id);
    state = state.where((m) => m.id != id).toList();
  }
}

final bookmarksProvider = StateNotifierProvider<BookmarksNotifier, List<Bookmark>>((ref) {
  return BookmarksNotifier(ref);
});
