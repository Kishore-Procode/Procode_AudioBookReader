import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/core/constants/app_constants.dart';
import 'package:procode_offline_audiobook_player/features/library/presentation/providers/library_provider.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/audiobook_card.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/glass_container.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final List<String> _recentSearches = ['Sci-Fi', 'William Gibson', 'Carl Sagan', 'Turing'];

  final List<CategoryTileData> _categories = [
    CategoryTileData(name: 'Sci-Fi', color: AppTheme.primary, icon: Icons.rocket_launch_rounded),
    CategoryTileData(name: 'Thriller', color: Colors.redAccent, icon: Icons.flash_on_rounded),
    CategoryTileData(name: 'Philosophy', color: AppTheme.secondary, icon: Icons.psychology_rounded),
    CategoryTileData(name: 'Business', color: Colors.lightGreenAccent, icon: Icons.wallet_rounded),
    CategoryTileData(name: 'Technology', color: Colors.cyan, icon: Icons.memory_rounded),
    CategoryTileData(name: 'Design', color: Colors.indigoAccent, icon: Icons.palette_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    final libraryState = ref.watch(libraryProvider);
    final libraryNotifier = ref.read(libraryProvider.notifier);
    final books = libraryState.filteredBooks;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.containerMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppConstants.containerMargin),
              // Search Input field
              TextField(
                controller: _searchController,
                onChanged: (val) => libraryNotifier.setSearchQuery(val),
                decoration: InputDecoration(
                  hintText: 'Search audiobooks, authors, categories...',
                  hintStyle: TextStyle(color: AppTheme.outline.withOpacity(0.6)),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.outline),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, color: AppTheme.outline),
                          onPressed: () {
                            _searchController.clear();
                            libraryNotifier.setSearchQuery('');
                          },
                        )
                      : null,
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
                  contentPadding: const EdgeInsets.symmetric(vertical: 14.0),
                ),
                style: const TextStyle(color: AppTheme.onSurface),
              ),

              const SizedBox(height: AppConstants.stackLg),

              // Conditional search query layouts
              Expanded(
                child: _searchController.text.isNotEmpty
                    ? _buildSearchResults(books)
                    : SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Recent searches list
                            if (_recentSearches.isNotEmpty) ...[
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Recent Searches',
                                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          color: AppTheme.onSurface,
                                          fontWeight: FontWeight.bold,
                                        ),
                                  ),
                                  TextButton(
                                    child: const Text('Clear', style: TextStyle(color: AppTheme.outline)),
                                    onPressed: () {
                                      setState(() {
                                        _recentSearches.clear();
                                      });
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppConstants.stackSm),
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: _recentSearches.map((keyword) {
                                    return GestureDetector(
                                      onTap: () {
                                        _searchController.text = keyword;
                                        libraryNotifier.setSearchQuery(keyword);
                                      },
                                      child: Container(
                                        margin: const EdgeInsets.only(right: 8.0),
                                        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                        decoration: BoxDecoration(
                                          color: AppTheme.surfaceContainerLow,
                                          borderRadius: BorderRadius.circular(20.0),
                                          border: Border.all(color: Colors.white10, width: 1.0),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(Icons.history_rounded, size: 14.0, color: AppTheme.outline),
                                            const SizedBox(width: 6.0),
                                            Text(
                                              keyword,
                                              style: const TextStyle(
                                                color: AppTheme.onSurfaceVariant,
                                                fontSize: 12.0,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),
                              const SizedBox(height: AppConstants.stackLg),
                            ],

                            // Browse categories Title
                            Text(
                              'Browse Categories',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    color: AppTheme.onSurface,
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: AppConstants.stackMd),

                            // Categories Bento Grid
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                crossAxisSpacing: AppConstants.gutter,
                                mainAxisSpacing: AppConstants.gutter,
                                childAspectRatio: 1.6,
                              ),
                              itemCount: _categories.length,
                              itemBuilder: (context, index) {
                                final cat = _categories[index];
                                return GestureDetector(
                                  onTap: () {
                                    _searchController.text = cat.name;
                                    libraryNotifier.setSearchQuery(cat.name);
                                  },
                                  child: GlassContainer(
                                    borderRadius: 16.0,
                                    padding: const EdgeInsets.all(16.0),
                                    shadow: AppConstants.accentGlow(cat.color),
                                    child: Stack(
                                      children: [
                                        Positioned(
                                          bottom: -10,
                                          right: -10,
                                          child: Icon(
                                            cat.icon,
                                            size: 64.0,
                                            color: cat.color.withOpacity(0.15),
                                          ),
                                        ),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Icon(cat.icon, color: cat.color, size: 28.0),
                                            Text(
                                              cat.name,
                                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 32.0),
                          ],
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(List<dynamic> results) {
    if (results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off_rounded, size: 72.0, color: AppTheme.outline.withOpacity(0.3)),
            const SizedBox(height: 16.0),
            Text(
              'No results found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppTheme.onSurfaceVariant,
                  ),
            ),
            const SizedBox(height: 8.0),
            const Text('Check your spelling or search other categories'),
          ],
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.only(top: 8.0, bottom: 24.0),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: AppConstants.gutter,
        mainAxisSpacing: AppConstants.gutter,
        childAspectRatio: 0.65,
      ),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final book = results[index];
        return AudiobookCard(book: book, type: CardType.grid);
      },
    );
  }
}

class CategoryTileData {
  final String name;
  final Color color;
  final IconData icon;

  CategoryTileData({
    required this.name,
    required this.color,
    required this.icon,
  });
}
