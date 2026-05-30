import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/shared/models/audiobook.dart';
import 'package:procode_offline_audiobook_player/features/player/presentation/providers/playback_provider.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/glass_container.dart';
import 'package:go_router/go_router.dart';

enum CardType { grid, list, bento }

class AudiobookCard extends ConsumerWidget {
  final Audiobook book;
  final CardType type;

  const AudiobookCard({
    Key? key,
    required this.book,
    this.type = CardType.grid,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (type) {
      case CardType.grid:
        return _buildGridCard(context, ref);
      case CardType.list:
        return _buildListCard(context, ref);
      case CardType.bento:
        return _buildBentoCard(context, ref);
    }
  }

  Widget _buildGridCard(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => context.push('/details/${book.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Cover Art with Play Button Overlay on Hover Simulation
          AspectRatio(
            aspectRatio: 1.0,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.white10, width: 1.0),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    offset: const Offset(0, 8),
                    blurRadius: 16.0,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16.0),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.network(
                      book.coverUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (c, o, s) => Container(color: AppTheme.surfaceContainerHigh),
                    ),
                    // Glassy badge for duration
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(6.0),
                        ),
                        child: Text(
                          '${book.duration.inHours}h ${book.duration.inMinutes.remainder(60)}m',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppTheme.onSurface,
                                fontSize: 10,
                              ),
                        ),
                      ),
                    ),
                    // Download Badge
                    if (book.isDownloaded)
                      Positioned(
                        top: 8,
                        right: 8,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.green.withOpacity(0.85),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.download_done,
                            size: 12,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8.0),
          // Metadata
          Text(
            book.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 2.0),
          Text(
            book.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  Widget _buildListCard(BuildContext context, WidgetRef ref) {
    final isCurrent = ref.watch(playbackProvider).currentBook?.id == book.id;

    return GestureDetector(
      onTap: () => context.push('/details/${book.id}'),
      child: GlassContainer(
        borderRadius: 16.0,
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // Cover image
            Container(
              width: 72,
              height: 108,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.0),
                border: Border.all(color: Colors.white10, width: 1.0),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8.0),
                child: Image.network(
                  book.coverUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (c, o, s) => Container(color: AppTheme.surfaceContainerHigh),
                ),
              ),
            ),
            const SizedBox(width: 16.0),
            // Text Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: isCurrent ? AppTheme.primary : AppTheme.onSurface,
                        ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    book.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12.0),
                  // Progress indicator
                  if (book.lastPosition > Duration.zero) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${(book.progressPercentage * 100).toInt()}% Completed',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: AppTheme.primary,
                                fontSize: 10,
                              ),
                        ),
                        Text(
                          book.remainingTimeString,
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                              ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6.0),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10.0),
                      child: LinearProgressIndicator(
                        value: book.progressPercentage,
                        minHeight: 4,
                        backgroundColor: AppTheme.surfaceContainerHighest,
                        color: AppTheme.primary,
                      ),
                    ),
                  ] else ...[
                    Row(
                      children: [
                        const Icon(Icons.play_circle_outline, size: 14, color: AppTheme.outline),
                        const SizedBox(width: 4.0),
                        Text(
                          'Not started',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                              ),
                        ),
                        const SizedBox(width: 8.0),
                        Text(
                          '•  ${book.duration.inHours}h ${book.duration.inMinutes.remainder(60)}m',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                fontSize: 10,
                              ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 8.0),
            // Play Button action
            IconButton(
              icon: Icon(
                isCurrent && ref.watch(playbackProvider).isPlaying
                    ? Icons.pause_circle_filled
                    : Icons.play_circle_filled,
                size: 32.0,
                color: AppTheme.primary,
              ),
              onPressed: () {
                ref.read(playbackProvider.notifier).selectBook(book);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBentoCard(BuildContext context, WidgetRef ref) {
    return GestureDetector(
      onTap: () => context.push('/details/${book.id}'),
      child: GlassContainer(
        borderRadius: 20.0,
        height: 240,
        child: Stack(
          children: [
            // Dark planet-style gradient background overlay
            Positioned.fill(
              child: Opacity(
                opacity: 0.35,
                child: Image.network(
                  book.coverUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (c, o, s) => Container(),
                ),
              ),
            ),
            Positioned.fill(
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.black87,
                      Colors.transparent,
                    ],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  ),
                ),
              ),
            ),
            // Details in Bento
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
                    decoration: BoxDecoration(
                      color: AppTheme.secondary.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(4.0),
                      border: Border.all(color: AppTheme.secondary.withOpacity(0.4), width: 1.0),
                    ),
                    child: Text(
                      'FAVORITE SELECTION',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: AppTheme.secondary,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    book.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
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
            // Floating play button
            Positioned(
              bottom: 20.0,
              right: 20.0,
              child: Container(
                padding: const EdgeInsets.all(12.0),
                decoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppTheme.onPrimary,
                  size: 28,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
