import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/core/constants/app_constants.dart';
import 'package:procode_offline_audiobook_player/features/player/presentation/providers/playback_provider.dart';
import 'package:procode_offline_audiobook_player/features/library/presentation/providers/library_provider.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/glass_container.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/audiobook_card.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final libraryState = ref.watch(libraryProvider);
    final playbackState = ref.watch(playbackProvider);
    final continueBook = playbackState.currentBook ?? libraryState.allBooks[0];

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.containerMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting Top bar
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good evening, Dev',
                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 4.0),
                      Text(
                        'Ready to dive back into your world?',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceContainerHigh,
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: const Icon(Icons.notifications_none_rounded, color: AppTheme.primary),
                      onPressed: () {},
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.stackLg),

              // Continue Listening Hero Card
              Text(
                'Continue Listening',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppConstants.stackMd),
              _buildContinueHero(context, ref, continueBook, playbackState),
              const SizedBox(height: AppConstants.stackLg),

              // Recently Played Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Recently Played',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppTheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  TextButton(
                    onPressed: () => context.go('/library'),
                    child: const Text('View All', style: TextStyle(color: AppTheme.primary)),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.stackSm),
              _buildRecentRow(ref, libraryState),
              const SizedBox(height: AppConstants.stackLg),

              // Bento Grid Favorites
              Text(
                'Your Favorites',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: AppTheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: AppConstants.stackMd),
              _buildFavoritesBento(ref, libraryState),
              const SizedBox(height: 24.0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContinueHero(
      BuildContext context, WidgetRef ref, dynamic book, PlaybackState playbackState) {
    final isCurrentPlaying = playbackState.currentBook?.id == book.id && playbackState.isPlaying;

    return GlassContainer(
      borderRadius: 24.0,
      padding: const EdgeInsets.all(20.0),
      shadow: AppConstants.primaryGlow(AppTheme.primary),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Large Cover
              GestureDetector(
                onTap: () => context.push('/details/${book.id}'),
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12.0),
                    border: Border.all(color: Colors.white12, width: 1.0),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      )
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12.0),
                    child: Image.network(
                      book.coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (c, o, s) => Container(color: AppTheme.surfaceContainerHigh),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16.0),
              // Meta details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerHighest,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.white10, width: 1),
                          ),
                          child: Text(
                            book.category,
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  fontSize: 9,
                                  color: AppTheme.onSurfaceVariant,
                                ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8.0),
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 20.0,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4.0),
                    Text(
                      'By ${book.author} • Narrated by ${book.narrator}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20.0),
          // Progress bar tracking simulated position
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Chapter ${playbackState.currentBook?.id == book.id ? playbackState.currentChapterIndex + 1 : 1}: The Void',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.primary,
                    ),
              ),
              Text(
                playbackState.currentBook?.id == book.id
                    ? '${(playbackState.currentPosition.inSeconds / book.duration.inSeconds * 100).toInt()}%'
                    : '${(book.progressPercentage * 100).toInt()}%',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
          const SizedBox(height: 8.0),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.0),
            child: LinearProgressIndicator(
              value: playbackState.currentBook?.id == book.id
                  ? playbackState.currentPosition.inSeconds / book.duration.inSeconds
                  : book.progressPercentage,
              minHeight: 6.0,
              backgroundColor: AppTheme.surfaceContainerHighest,
              color: AppTheme.primary,
            ),
          ),
          const SizedBox(height: 16.0),
          // Action triggers
          Row(
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.onPrimary,
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                ),
                icon: Icon(
                  isCurrentPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: AppTheme.onPrimary,
                ),
                label: Text(
                  isCurrentPlaying ? 'Pause' : 'Resume',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  ref.read(playbackProvider.notifier).selectBook(book);
                },
              ),
              const SizedBox(width: 12.0),
              // Dynamic bookmark button
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white10, width: 1),
                  shape: BoxShape.circle,
                ),
                child: IconButton(
                  icon: const Icon(Icons.bookmark_add_outlined, color: AppTheme.onSurface),
                  onPressed: () {
                    ref.read(playbackProvider.notifier).selectBook(book);
                    context.push('/bookmarks/${book.id}');
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRecentRow(WidgetRef ref, LibraryState state) {
    final recentBooks = state.allBooks.take(4).toList();

    return SizedBox(
      height: 196,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        clipBehavior: Clip.none,
        itemCount: recentBooks.length,
        itemBuilder: (context, index) {
          final book = recentBooks[index];
          return Container(
            width: 120,
            margin: const EdgeInsets.only(right: AppConstants.gutter),
            child: AudiobookCard(book: book, type: CardType.grid),
          );
        },
      ),
    );
  }

  Widget _buildFavoritesBento(WidgetRef ref, LibraryState state) {
    final favorites = state.allBooks.where((b) => b.isFavorite).toList();

    if (favorites.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Text(
            'No favorites selected yet.',
            style: TextStyle(color: AppTheme.outline),
          ),
        ),
      );
    }

    final staffPick = favorites[0];
    final otherFavorites = favorites.skip(1).take(2).toList();

    return Column(
      children: [
        // Staff pick Hero bento Card
        AudiobookCard(book: staffPick, type: CardType.bento),
        if (otherFavorites.isNotEmpty) ...[
          const SizedBox(height: AppConstants.gutter),
          // Additional favorite items stacked as clean lists
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: otherFavorites.length,
            itemBuilder: (context, index) {
              final book = otherFavorites[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: AudiobookCard(book: book, type: CardType.list),
              );
            },
          ),
        ],
      ],
    );
  }
}
