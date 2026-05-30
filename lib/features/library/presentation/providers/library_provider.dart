import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/shared/models/audiobook.dart';
import 'package:procode_offline_audiobook_player/shared/providers/db_providers.dart';
import 'package:procode_offline_audiobook_player/services/storage_scanner.dart';

enum LibrarySort { recent, title, duration }

class LibraryState {
  final List<Audiobook> allBooks;
  final String searchQuery;
  final String selectedCategory; 
  final bool filterDownloadedOnly;
  final bool filterFavoritesOnly;
  final LibrarySort sortBy;
  final bool isGridView;
  final bool isLoading;

  LibraryState({
    required this.allBooks,
    this.searchQuery = '',
    this.selectedCategory = 'All',
    this.filterDownloadedOnly = false,
    this.filterFavoritesOnly = false,
    this.sortBy = LibrarySort.recent,
    this.isGridView = true,
    this.isLoading = false,
  });

  List<Audiobook> get filteredBooks {
    List<Audiobook> books = List.from(allBooks);

    // Search keyword query filters
    if (searchQuery.isNotEmpty) {
      books = books.where((b) {
        final query = searchQuery.toLowerCase();
        return b.title.toLowerCase().contains(query) ||
            b.author.toLowerCase().contains(query) ||
            b.narrator.toLowerCase().contains(query);
      }).toList();
    }

    // Category genre filters
    if (selectedCategory != 'All') {
      books = books.where((b) => b.category.toLowerCase() == selectedCategory.toLowerCase()).toList();
    }

    // Downloaded status filters
    if (filterDownloadedOnly) {
      books = books.where((b) => b.isDownloaded).toList();
    }

    // Favorite status filters
    if (filterFavoritesOnly) {
      books = books.where((b) => b.isFavorite).toList();
    }

    // Sorting arrangements
    switch (sortBy) {
      case LibrarySort.recent:
        break;
      case LibrarySort.title:
        books.sort((a, b) => a.title.compareTo(b.title));
        break;
      case LibrarySort.duration:
        books.sort((a, b) => b.duration.compareTo(a.duration));
        break;
    }

    return books;
  }

  LibraryState copyWith({
    List<Audiobook>? allBooks,
    String? searchQuery,
    String? selectedCategory,
    bool? filterDownloadedOnly,
    bool? filterFavoritesOnly,
    LibrarySort? sortBy,
    bool? isGridView,
    bool? isLoading,
  }) {
    return LibraryState(
      allBooks: allBooks ?? this.allBooks,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      filterDownloadedOnly: filterDownloadedOnly ?? this.filterDownloadedOnly,
      filterFavoritesOnly: filterFavoritesOnly ?? this.filterFavoritesOnly,
      sortBy: sortBy ?? this.sortBy,
      isGridView: isGridView ?? this.isGridView,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class LibraryNotifier extends StateNotifier<LibraryState> {
  final Ref _ref;
  final StorageScanner _scanner = StorageScanner();

  LibraryNotifier(this._ref) : super(LibraryState(allBooks: [], isLoading: true)) {
    loadAudiobooks();
  }

  // --- Read Database entries on boot ---
  Future<void> loadAudiobooks() async {
    state = state.copyWith(isLoading: true);
    try {
      final repo = _ref.read(audiobookRepositoryProvider);
      final books = await repo.getAudiobooks();
      state = state.copyWith(allBooks: books, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false);
    }
  }

  // --- Real-time progress updates ---
  void updateLocalBookProgress(String bookId, Duration position) {
    state = state.copyWith(
      allBooks: state.allBooks.map((b) {
        if (b.id == bookId) {
          return b.copyWith(lastPosition: position);
        }
        return b;
      }).toList(),
    );
  }

  // --- Toggle Audiobook Favorites ---
  Future<void> toggleFavorite(String id) async {
    final repo = _ref.read(audiobookRepositoryProvider);
    await repo.toggleFavorite(id);
    
    state = state.copyWith(
      allBooks: state.allBooks.map((b) {
        if (b.id == id) {
          return b.copyWith(isFavorite: !b.isFavorite);
        }
        return b;
      }).toList(),
    );
  }

  // --- Toggle Audiobook download ---
  Future<void> toggleDownload(String id) async {
    final repo = _ref.read(audiobookRepositoryProvider);
    final matchIndex = state.allBooks.indexWhere((b) => b.id == id);
    if (matchIndex != -1) {
      final updated = state.allBooks[matchIndex].copyWith(
        isDownloaded: !state.allBooks[matchIndex].isDownloaded,
      );
      await repo.saveAudiobook(updated);
      
      state = state.copyWith(
        allBooks: state.allBooks.map((b) {
          if (b.id == id) {
            return updated;
          }
          return b;
        }).toList(),
      );
    }
  }

  // --- Perform active recursive storage search ---
  Future<void> scanStoragePlaceholders() async {
    state = state.copyWith(isLoading: true);
    try {
      final newBooks = await _scanner.scanAndImportDirectory();
      if (newBooks.isNotEmpty) {
        final repo = _ref.read(audiobookRepositoryProvider);
        
        // Save found listings directly into persistent boxes
        final List<Audiobook> combinedList = List.from(state.allBooks);
        for (var b in newBooks) {
          if (!combinedList.any((existing) => existing.id == b.id)) {
            combinedList.add(b);
            await repo.saveAudiobook(b);
          }
        }
        
        state = state.copyWith(allBooks: combinedList, isLoading: false);
      } else {
        state = state.copyWith(isLoading: false);
      }
    } catch (e) {
      state = state.copyWith(isLoading: false);
      rethrow; // SnackBar notification intercepts error
    }
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  void selectCategory(String category) {
    state = state.copyWith(selectedCategory: category);
  }

  void toggleDownloadedFilter() {
    state = state.copyWith(filterDownloadedOnly: !state.filterDownloadedOnly);
  }

  void toggleFavoritesFilter() {
    state = state.copyWith(filterFavoritesOnly: !state.filterFavoritesOnly);
  }

  void setSortBy(LibrarySort sort) {
    state = state.copyWith(sortBy: sort);
  }

  void toggleGridView() {
    state = state.copyWith(isGridView: !state.isGridView);
  }
}

final libraryProvider = StateNotifierProvider<LibraryNotifier, LibraryState>((ref) {
  return LibraryNotifier(ref);
});
