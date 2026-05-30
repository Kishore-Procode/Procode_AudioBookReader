import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/core/constants/app_constants.dart';
import 'package:procode_offline_audiobook_player/core/utils/time_formatter.dart';
import 'package:procode_offline_audiobook_player/features/player/presentation/providers/playback_provider.dart';
import 'package:procode_offline_audiobook_player/features/bookmarks/presentation/providers/bookmarks_provider.dart';
import 'package:procode_offline_audiobook_player/features/library/presentation/providers/library_provider.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/glass_container.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/custom_waveform.dart';
import 'package:procode_offline_audiobook_player/shared/models/audiobook.dart';
import 'package:go_router/go_router.dart';

class FullPlayerScreen extends ConsumerWidget {
  const FullPlayerScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playbackState = ref.watch(playbackProvider);
    final playbackNotifier = ref.read(playbackProvider.notifier);
    final libraryNotifier = ref.read(libraryProvider.notifier);
    final bookmarksNotifier = ref.read(bookmarksProvider.notifier);

    final book = playbackState.currentBook;
    if (book == null) {
      return const Scaffold(body: Center(child: Text('No book selected')));
    }

    final double progress = book.duration.inSeconds > 0
        ? playbackState.currentPosition.inSeconds / book.duration.inSeconds
        : 0.0;

    final isFav = ref.watch(libraryProvider).allBooks.firstWhere((b) => b.id == book.id).isFavorite;

    return Scaffold(
      body: Stack(
        children: [
          // Background blurred cover backdrop
          Positioned.fill(
            child: Container(
              color: AppTheme.background,
              child: Opacity(
                opacity: 0.22,
                child: Image.network(
                  book.coverUrl,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 45.0, sigmaY: 45.0),
              child: Container(color: Colors.transparent),
            ),
          ),

          // Main contents — wrapped in scroll so small screens never overflow
          SafeArea(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // Top Custom Header
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.containerMargin,
                          vertical: AppConstants.stackSm,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.expand_more_rounded, size: 32.0),
                              onPressed: () => context.pop(),
                            ),
                            Text(
                              'Now Playing',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: AppTheme.onSurface,
                                  ),
                            ),
                            IconButton(
                              icon: Icon(
                                isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                                color: isFav ? Colors.redAccent : AppTheme.onSurface,
                              ),
                              onPressed: () {
                                libraryNotifier.toggleFavorite(book.id);
                              },
                            ),
                          ],
                        ),
                      ),

                      const Spacer(),

                      // Giant cover Art with premium radial shadow glow
                      Container(
                        width: 260,
                        height: 260,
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

                      const SizedBox(height: 20.0),

                      // Title details
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppConstants.containerMargin),
                        child: Column(
                          children: [
                            Text(
                              book.title,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 24.0,
                                  ),
                            ),
                            const SizedBox(height: 4.0),
                            Text(
                              'By ${book.author} • Narrated by ${book.narrator}',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: AppTheme.onSurfaceVariant,
                                  ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16.0),

                      // Interactive progress Waveform bars
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 40.0),
                        child: CustomWaveform(isPlaying: playbackState.isPlaying),
                      ),

                      const SizedBox(height: AppConstants.stackSm),

                      // Seeking Track Controls Panel
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppConstants.containerMargin),
                        child: GlassContainer(
                          borderRadius: 24.0,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
                          child: Column(
                            children: [
                              // Slider seekbar
                              Slider(
                                value: progress.clamp(0.0, 1.0),
                                onChanged: (val) {
                                  final targetSec = (val * book.duration.inSeconds).floor();
                                  playbackNotifier.seek(Duration(seconds: targetSec));
                                },
                              ),
                              // Timing labels
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      TimeFormatter.formatFull(playbackState.currentPosition),
                                      style: Theme.of(context).textTheme.labelSmall,
                                    ),
                                    Text(
                                      '-${TimeFormatter.formatFull(book.duration - playbackState.currentPosition)}',
                                      style: Theme.of(context).textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12.0),

                              // Playback Control triggers
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  // Rewind 10s
                                  IconButton(
                                    icon: const Icon(Icons.replay_10_rounded, size: 28.0),
                                    onPressed: () => playbackNotifier.skipBackward(10),
                                  ),
                                  // Skip previous chapter
                                  IconButton(
                                    icon: const Icon(Icons.skip_previous_rounded, size: 36.0),
                                    onPressed: () {
                                      if (playbackState.currentChapterIndex > 0) {
                                        playbackNotifier.skipToChapter(playbackState.currentChapterIndex - 1);
                                      }
                                    },
                                  ),
                                  // Giant Play Pause circle
                                  GestureDetector(
                                    onTap: () => playbackNotifier.togglePlay(),
                                    child: Container(
                                      padding: const EdgeInsets.all(16.0),
                                      decoration: BoxDecoration(
                                        color: AppTheme.primary,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppTheme.primary.withOpacity(0.4),
                                            blurRadius: 20.0,
                                            spreadRadius: 2.0,
                                          )
                                        ],
                                      ),
                                      child: Icon(
                                        playbackState.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                                        size: 40.0,
                                        color: AppTheme.onPrimary,
                                      ),
                                    ),
                                  ),
                                  // Skip next chapter
                                  IconButton(
                                    icon: const Icon(Icons.skip_next_rounded, size: 36.0),
                                    onPressed: () {
                                      if (playbackState.currentChapterIndex < book.chapters.length - 1) {
                                        playbackNotifier.skipToChapter(playbackState.currentChapterIndex + 1);
                                      }
                                    },
                                  ),
                                  // Fast forward 30s
                                  IconButton(
                                    icon: const Icon(Icons.forward_30_rounded, size: 28.0),
                                    onPressed: () => playbackNotifier.skipForward(30),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 12.0),
                              const Divider(color: Colors.white10, height: 1.0),
                              const SizedBox(height: 12.0),

                              // Secondary actions (Speed, Sleep timer, Add Bookmark)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildSpeedSelector(context, playbackState, playbackNotifier),
                                  _buildSleepTimerSelector(context, playbackState, playbackNotifier),
                                  _buildBookmarkTrigger(context, bookmarksNotifier, book.id, playbackState.currentPosition),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 8.0),

                      // Swipe-up Queue Chapters handle trigger
                      GestureDetector(
                        onTap: () => _showQueueBottomSheet(context, book, playbackState, playbackNotifier),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceContainerLow.withOpacity(0.9),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
                            border: const Border(top: BorderSide(color: Colors.white10, width: 1)),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // handle bar
                              Container(
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: AppTheme.outline,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(height: 10.0),
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'UP NEXT',
                                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                color: AppTheme.primary,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        const SizedBox(height: 2.0),
                                        Text(
                                          playbackState.currentChapterIndex < book.chapters.length - 1
                                              ? book.chapters[playbackState.currentChapterIndex + 1]
                                              : 'End of Audiobook',
                                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                fontWeight: FontWeight.bold,
                                                color: AppTheme.onSurface,
                                              ),
                                        ),
                                      ],
                                    ),
                                    const Icon(Icons.format_list_bulleted_rounded, color: AppTheme.onSurfaceVariant),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedSelector(
      BuildContext context, PlaybackState state, PlaybackNotifier notifier) {
    return PopupMenuButton<double>(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      color: AppTheme.surfaceContainer,
      onSelected: (val) => notifier.setSpeed(val),
      itemBuilder: (context) => [
        const PopupMenuItem(value: 0.8, child: Text('0.8x (Slow)')),
        const PopupMenuItem(value: 1.0, child: Text('1.0x (Normal)')),
        const PopupMenuItem(value: 1.25, child: Text('1.25x (Recommended)')),
        const PopupMenuItem(value: 1.5, child: Text('1.5x (Fast)')),
        const PopupMenuItem(value: 2.0, child: Text('2.0x (Speedy)')),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.speed_rounded, color: AppTheme.outline),
          const SizedBox(height: 4.0),
          Text(
            '${state.speed}x',
            style: const TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildSleepTimerSelector(
      BuildContext context, PlaybackState state, PlaybackNotifier notifier) {
    return PopupMenuButton<Duration>(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)),
      color: AppTheme.surfaceContainer,
      onSelected: (val) {
        if (val == Duration.zero) {
          notifier.cancelSleepTimer();
        } else {
          notifier.setSleepTimer(val);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(value: Duration.zero, child: Text('Off')),
        const PopupMenuItem(value: Duration(minutes: 15), child: Text('15 minutes')),
        const PopupMenuItem(value: Duration(minutes: 30), child: Text('30 minutes')),
        const PopupMenuItem(value: Duration(minutes: 45), child: Text('45 minutes')),
        const PopupMenuItem(value: Duration(minutes: 60), child: Text('60 minutes')),
      ],
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.bedtime_rounded,
            color: state.sleepTimerDuration != null ? AppTheme.primary : AppTheme.outline,
          ),
          const SizedBox(height: 4.0),
          Text(
            state.sleepTimerDuration != null
                ? '${state.sleepTimerDuration!.inMinutes}m'
                : 'Sleep',
            style: TextStyle(
              fontSize: 12,
              color: state.sleepTimerDuration != null ? AppTheme.primary : AppTheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookmarkTrigger(
      BuildContext context, BookmarksNotifier notifier, String bookId, Duration position) {
    return GestureDetector(
      onTap: () {
        final textController = TextEditingController();
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: AppTheme.surfaceContainer,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
            title: Text(
              'Add Bookmark at ${TimeFormatter.formatShort(position)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            content: TextField(
              controller: textController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Enter note description...',
                hintStyle: TextStyle(color: AppTheme.outline.withOpacity(0.6)),
                filled: true,
                fillColor: AppTheme.surfaceContainerLow,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
              ),
              style: const TextStyle(color: AppTheme.onSurface),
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
                child: const Text('Save Note', style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: () {
                  notifier.addBookmark(bookId, position, textController.text.trim().isEmpty ? null : textController.text.trim());
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Bookmark note saved successfully!')),
                  );
                },
              ),
            ],
          ),
        );
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.bookmark_add_outlined, color: AppTheme.outline),
          SizedBox(height: 4.0),
          Text(
            'Save',
            style: TextStyle(fontSize: 12, color: AppTheme.onSurfaceVariant, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  void _showQueueBottomSheet(
      BuildContext context, Audiobook book, PlaybackState state, PlaybackNotifier notifier) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceContainerLow,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.outline,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20.0),
                  Text(
                    'Chapters Outline',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppTheme.onSurface,
                        ),
                  ),
                  const SizedBox(height: 16.0),
                  Expanded(
                    child: ListView.builder(
                      itemCount: book.chapters.length,
                      itemBuilder: (context, index) {
                        final chapter = book.chapters[index];
                        final isPlayingThis = state.currentChapterIndex == index;

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8.0),
                          child: GlassContainer(
                            borderRadius: 12.0,
                            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
                            child: Row(
                              children: [
                                Icon(
                                  isPlayingThis ? Icons.volume_up_rounded : Icons.play_arrow_rounded,
                                  color: isPlayingThis ? AppTheme.primary : AppTheme.outline,
                                  size: 20.0,
                                ),
                                const SizedBox(width: 16.0),
                                Expanded(
                                  child: Text(
                                    chapter,
                                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                          color: isPlayingThis ? AppTheme.primary : AppTheme.onSurface,
                                          fontWeight: isPlayingThis ? FontWeight.bold : FontWeight.normal,
                                        ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    notifier.skipToChapter(index);
                                    Navigator.pop(context);
                                  },
                                  child: Text(
                                    'Skip To',
                                    style: TextStyle(
                                      color: isPlayingThis ? AppTheme.primary : AppTheme.outline,
                                      fontSize: 12.0,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
