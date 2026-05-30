import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/core/constants/app_constants.dart';
import 'package:procode_offline_audiobook_player/features/library/presentation/providers/library_provider.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/audiobook_card.dart';


class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libraryState = ref.watch(libraryProvider);
    final libraryNotifier = ref.read(libraryProvider.notifier);
    final books = libraryState.filteredBooks;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top action bar
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.containerMargin,
                AppConstants.containerMargin,
                AppConstants.containerMargin,
                AppConstants.stackSm,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Your Library',
                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  Row(
                    children: [
                      // Grid/List toggle button
                      IconButton(
                        icon: Icon(
                          libraryState.isGridView ? Icons.view_list_rounded : Icons.grid_view_rounded,
                          color: AppTheme.primary,
                        ),
                        onPressed: () {
                          libraryNotifier.toggleGridView();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Search Bar & Filter Chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.containerMargin),
              child: TextField(
                onChanged: (val) => libraryNotifier.setSearchQuery(val),
                decoration: InputDecoration(
                  hintText: 'Search your library...',
                  hintStyle: TextStyle(color: AppTheme.outline.withOpacity(0.6)),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.outline),
                  filled: true,
                  fillColor: AppTheme.surfaceContainerLow,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: const BorderSide(color: Colors.white10, width: 1.0),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: const BorderSide(color: Colors.white10, width: 1.0),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30.0),
                    borderSide: const BorderSide(color: AppTheme.primary, width: 1.0),
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
                ),
                style: const TextStyle(color: AppTheme.onSurface),
              ),
            ),

            const SizedBox(height: AppConstants.stackMd),

            // Horizontal Filter Chips row
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppConstants.containerMargin),
              child: Row(
                children: [
                  _buildFilterChip(
                    context,
                    'All',
                    libraryState.selectedCategory == 'All' &&
                        !libraryState.filterDownloadedOnly &&
                        !libraryState.filterFavoritesOnly,
                    () {
                      libraryNotifier.selectCategory('All');
                      if (libraryState.filterDownloadedOnly) libraryNotifier.toggleDownloadedFilter();
                      if (libraryState.filterFavoritesOnly) libraryNotifier.toggleFavoritesFilter();
                    },
                  ),
                  _buildFilterChip(
                    context,
                    'Downloaded',
                    libraryState.filterDownloadedOnly,
                    () => libraryNotifier.toggleDownloadedFilter(),
                  ),
                  _buildFilterChip(
                    context,
                    'Favorites',
                    libraryState.filterFavoritesOnly,
                    () => libraryNotifier.toggleFavoritesFilter(),
                  ),
                  _buildFilterChip(
                    context,
                    'Sci-Fi',
                    libraryState.selectedCategory == 'Sci-Fi',
                    () => libraryNotifier.selectCategory('Sci-Fi'),
                  ),
                  _buildFilterChip(
                    context,
                    'Thriller',
                    libraryState.selectedCategory == 'Thriller',
                    () => libraryNotifier.selectCategory('Thriller'),
                  ),
                  _buildFilterChip(
                    context,
                    'Philosophy',
                    libraryState.selectedCategory == 'Philosophy',
                    () => libraryNotifier.selectCategory('Philosophy'),
                  ),
                  // Sort Trigger Dropdown Action Chip
                  const SizedBox(width: 8.0),
                  _buildSortDropdown(context, libraryState, libraryNotifier),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.stackMd),

            // Audiobook Listing Canvas
            Expanded(
              child: books.isEmpty
                  ? _buildEmptyState(context)
                  : libraryState.isGridView
                      ? GridView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.containerMargin,
                            vertical: AppConstants.stackSm,
                          ),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: AppConstants.gutter,
                            mainAxisSpacing: AppConstants.gutter,
                            childAspectRatio: 0.65,
                          ),
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            final book = books[index];
                            return AudiobookCard(book: book, type: CardType.grid);
                          },
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppConstants.containerMargin,
                            vertical: AppConstants.stackSm,
                          ),
                          itemCount: books.length,
                          itemBuilder: (context, index) {
                            final book = books[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: AppConstants.gutter),
                              child: AudiobookCard(book: book, type: CardType.list),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      // Dynamic FAB for Mock Import Scans
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 72.0), // Above mobile bottom navigation
        child: FloatingActionButton(
          backgroundColor: AppTheme.primary,
          foregroundColor: AppTheme.onPrimary,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
          child: const Icon(Icons.add_to_photos_rounded),
          onPressed: () => _showScanDialog(context, libraryNotifier),
        ),
      ),
    );
  }

  Widget _buildFilterChip(BuildContext context, String label, bool isActive, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ChoiceChip(
        label: Text(label),
        selected: isActive,
        onSelected: (_) => onTap(),
        selectedColor: AppTheme.primary.withOpacity(0.2),
        backgroundColor: AppTheme.surfaceContainerLow,
        disabledColor: Colors.transparent,
        labelStyle: TextStyle(
          color: isActive ? AppTheme.primary : AppTheme.onSurfaceVariant,
          fontSize: 12.0,
          fontWeight: FontWeight.bold,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.0),
          side: BorderSide(
            color: isActive ? AppTheme.primary.withOpacity(0.4) : Colors.white10,
            width: 1.0,
          ),
        ),
        showCheckmark: false,
      ),
    );
  }

  Widget _buildSortDropdown(
      BuildContext context, LibraryState state, LibraryNotifier notifier) {
    return PopupMenuButton<LibrarySort>(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      color: AppTheme.surfaceContainer,
      onSelected: (sort) => notifier.setSortBy(sort),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: LibrarySort.recent,
          child: Text('Sort by: Recent Added'),
        ),
        const PopupMenuItem(
          value: LibrarySort.title,
          child: Text('Sort by: Alphabetical'),
        ),
        const PopupMenuItem(
          value: LibrarySort.duration,
          child: Text('Sort by: Book Size'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
        decoration: BoxDecoration(
          color: AppTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20.0),
          border: Border.all(color: Colors.white10, width: 1.0),
        ),
        child: Row(
          children: [
            const Icon(Icons.sort_rounded, size: 16.0, color: AppTheme.outline),
            const SizedBox(width: 6.0),
            Text(
              state.sortBy == LibrarySort.recent
                  ? 'Recent'
                  : state.sortBy == LibrarySort.title
                      ? 'Title'
                      : 'Duration',
              style: const TextStyle(fontSize: 12.0, color: AppTheme.onSurfaceVariant, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.library_music_rounded,
            size: 80.0,
            color: AppTheme.outline.withOpacity(0.4),
          ),
          const SizedBox(height: 16.0),
          Text(
            'No matching audiobooks',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8.0),
          Text(
            'Try widening your keyword search filters',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  void _showScanDialog(BuildContext context, LibraryNotifier notifier) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        title: const Text('Scan Storage Directories', style: TextStyle(fontWeight: FontWeight.bold)),
        content: const Text(
          'This action will scan your local disk directories (/Download, /Audiobooks) and index compatible audiobooks (.mp3, .m4b) directly into the app.',
        ),
        actions: [
          TextButton(
            child: const Text('Cancel', style: TextStyle(color: AppTheme.outline)),
            onPressed: () => Navigator.pop(context),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: AppTheme.onPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
            ),
            child: const Text('Scan Now', style: TextStyle(fontWeight: FontWeight.bold)),
            onPressed: () async {
              Navigator.pop(context);
              // Show mock scanner loader progress
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Scanning local device storage...'),
                  duration: Duration(seconds: 2),
                ),
              );
              await notifier.scanStoragePlaceholders();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Scan complete. 0 new audiobooks found.'),
                  backgroundColor: AppTheme.primaryContainer,
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
