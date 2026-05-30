import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/core/constants/app_constants.dart';
import 'package:procode_offline_audiobook_player/features/library/presentation/providers/library_provider.dart';
import 'package:procode_offline_audiobook_player/features/player/presentation/providers/playback_provider.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/glass_container.dart';
import 'package:go_router/go_router.dart';

class AudiobookDetailsScreen extends ConsumerStatefulWidget {
  final String bookId;

  const AudiobookDetailsScreen({
    Key? key,
    required this.bookId,
  }) : super(key: key);

  @override
  ConsumerState<AudiobookDetailsScreen> createState() => _AudiobookDetailsScreenState();
}

class _AudiobookDetailsScreenState extends ConsumerState<AudiobookDetailsScreen> {
  bool _isDescriptionExpanded = false;

  @override
  Widget build(BuildContext context) {
    final libraryState = ref.watch(libraryProvider);
    final playbackState = ref.watch(playbackProvider);
    final libraryNotifier = ref.read(libraryProvider.notifier);
    final playbackNotifier = ref.read(playbackProvider.notifier);

    final book = libraryState.allBooks.firstWhere(
      (b) => b.id == widget.bookId,
      orElse: () => libraryState.allBooks[0],
    );

    final isCurrentPlaying = playbackState.currentBook?.id == book.id && playbackState.isPlaying;

    return Scaffold(
      body: Stack(
        children: [
          // Blurred dynamic cover backdrop
          Positioned.fill(
            child: Container(
              color: AppTheme.background,
              child: Opacity(
                opacity: 0.18,
                child: Image.network(
                  book.coverUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 40.0, sigmaY: 40.0),
              child: Container(color: Colors.transparent),
            ),
          ),

          // Main scrollable content
          Positioned.fill(
            child: SafeArea(
              child: CustomScrollView(
                slivers: [
                  // Premium minimal AppBar
                  SliverAppBar(
                    leading: IconButton(
                      icon: const Icon(Icons.arrow_back_ios_new_rounded),
                      onPressed: () => context.pop(),
                    ),
                    actions: [
                      IconButton(
                        icon: Icon(
                          book.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                          color: book.isFavorite ? Colors.redAccent : AppTheme.onSurface,
                        ),
                        onPressed: () {
                          libraryNotifier.toggleFavorite(book.id);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.more_vert_rounded),
                        onPressed: () {},
                      ),
                    ],
                    pinned: true,
                    expandedHeight: 0,
                    backgroundColor: Colors.transparent,
                  ),

                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: AppConstants.containerMargin),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 16.0),
                          // Immersive Cover Art
                          Center(
                            child: Container(
                              width: 200,
                              height: 200,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(24.0),
                                border: Border.all(color: Colors.white24, width: 1.5),
                                boxShadow: AppConstants.primaryGlow(AppTheme.primary),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24.0),
                                child: Image.network(
                                  book.coverUrl,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24.0),

                          // Title and Authors
                          Center(
                            child: Column(
                              children: [
                                Text(
                                  book.title,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: -0.5,
                                      ),
                                ),
                                const SizedBox(height: 6.0),
                                Text(
                                  'By ${book.author}',
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: AppTheme.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                                const SizedBox(height: 4.0),
                                Text(
                                  'Narrated by ${book.narrator}',
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 28.0),

                          // Glassmorphic Meta Specifications
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              _buildMetaItem(context, Icons.hourglass_empty_rounded,
                                  '${book.duration.inHours}h ${book.duration.inMinutes.remainder(60)}m', 'Duration'),
                              _buildMetaSeparator(),
                              _buildMetaItem(context, Icons.label_outline_rounded, book.category, 'Genre'),
                              _buildMetaSeparator(),
                              _buildMetaItem(
                                  context,
                                  book.isDownloaded ? Icons.offline_pin_rounded : Icons.cloud_download_rounded,
                                  book.isDownloaded ? 'Offline' : 'Online',
                                  'Status'),
                            ],
                          ),

                          const SizedBox(height: AppConstants.stackLg),

                          // Solid Glow Play Button
                          SizedBox(
                            width: double.infinity,
                            height: 56.0,
                            child: ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppTheme.primary,
                                foregroundColor: AppTheme.onPrimary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(28.0),
                                ),
                                elevation: 8,
                                shadowColor: AppTheme.primary.withOpacity(0.4),
                              ),
                              icon: Icon(
                                isCurrentPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                size: 28.0,
                                color: AppTheme.onPrimary,
                              ),
                              label: Text(
                                isCurrentPlaying ? 'Pause Listening' : 'Start Listening',
                                style: const TextStyle(
                                  fontSize: 16.0,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              onPressed: () {
                                playbackNotifier.selectBook(book);
                              },
                            ),
                          ),

                          const SizedBox(height: AppConstants.gutter),

                          // Secondary actions (Download, Bookmark notes)
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                                    side: const BorderSide(color: Colors.white10, width: 1),
                                  ),
                                  icon: Icon(
                                    book.isDownloaded ? Icons.check_circle : Icons.download_rounded,
                                    color: book.isDownloaded ? Colors.green : AppTheme.onSurface,
                                  ),
                                  label: Text(
                                    book.isDownloaded ? 'Downloaded' : 'Download',
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                                  ),
                                  onPressed: () {
                                    libraryNotifier.toggleDownload(book.id);
                                  },
                                ),
                              ),
                              const SizedBox(width: AppConstants.gutter),
                              Expanded(
                                child: OutlinedButton.icon(
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 14.0),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
                                    side: const BorderSide(color: Colors.white10, width: 1),
                                  ),
                                  icon: const Icon(Icons.bookmarks_rounded, color: AppTheme.onSurface),
                                  label: const Text(
                                    'Bookmarks',
                                    style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.onSurface),
                                  ),
                                  onPressed: () {
                                    context.push('/bookmarks/${book.id}');
                                  },
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: AppConstants.stackLg),

                          // Description Section
                          Text(
                            'About this audiobook',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  color: AppTheme.onSurface,
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          const SizedBox(height: 12.0),
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _isDescriptionExpanded = !_isDescriptionExpanded;
                              });
                            },
                            child: AnimatedSize(
                              duration: const Duration(milliseconds: 300),
                              alignment: Alignment.topCenter,
                              child: Text(
                                book.description,
                                maxLines: _isDescriptionExpanded ? null : 3,
                                overflow: _isDescriptionExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
                                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                      color: AppTheme.onSurfaceVariant,
                                    ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 4.0),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () {
                                setState(() {
                                  _isDescriptionExpanded = !_isDescriptionExpanded;
                                });
                              },
                              child: Text(
                                _isDescriptionExpanded ? 'Read Less' : 'Read More',
                                style: const TextStyle(color: AppTheme.primary, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),

                          const SizedBox(height: AppConstants.stackMd),

                          // Chapter List Outline
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Chapters',
                                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                      color: AppTheme.onSurface,
                                      fontWeight: FontWeight.bold,
                                    ),
                              ),
                              Text(
                                '${book.chapters.length} tracks',
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.stackMd),
                        ],
                      ),
                    ),
                  ),

                  // Scrolling chapters
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final chapter = book.chapters[index];
                        final isPlayingThisChapter = playbackState.currentBook?.id == book.id &&
                            playbackState.currentChapterIndex == index;

                        return Container(
                          margin: const EdgeInsets.symmetric(
                            horizontal: AppConstants.containerMargin,
                            vertical: 6.0,
                          ),
                          child: GlassContainer(
                            borderRadius: 12.0,
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                            child: Row(
                              children: [
                                // Play icon / track indicator
                                Icon(
                                  isPlayingThisChapter ? Icons.volume_up_rounded : Icons.play_arrow_rounded,
                                  color: isPlayingThisChapter ? AppTheme.primary : AppTheme.outline,
                                  size: 20.0,
                                ),
                                const SizedBox(width: 16.0),
                                Expanded(
                                  child: Text(
                                    chapter,
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          color: isPlayingThisChapter ? AppTheme.primary : AppTheme.onSurface,
                                          fontWeight: isPlayingThisChapter ? FontWeight.bold : FontWeight.normal,
                                        ),
                                  ),
                                ),
                                // Jump directly to chapter index action trigger
                                GestureDetector(
                                  onTap: () {
                                    playbackNotifier.selectBook(book);
                                    playbackNotifier.skipToChapter(index);
                                  },
                                  child: Text(
                                    'Play Track',
                                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                          color: isPlayingThisChapter ? AppTheme.primary : AppTheme.outline,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      childCount: book.chapters.length,
                    ),
                  ),
                  const SliverToBoxAdapter(
                    child: SizedBox(height: 48.0),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetaItem(BuildContext context, IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, color: AppTheme.primary, size: 22),
        const SizedBox(height: 6.0),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 2.0),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildMetaSeparator() {
    return Container(
      width: 1,
      height: 32,
      color: Colors.white10,
    );
  }
}
