import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/core/constants/app_constants.dart';
import 'package:procode_offline_audiobook_player/core/utils/time_formatter.dart';
import 'package:procode_offline_audiobook_player/features/bookmarks/presentation/providers/bookmarks_provider.dart';
import 'package:procode_offline_audiobook_player/features/player/presentation/providers/playback_provider.dart';
import 'package:procode_offline_audiobook_player/features/library/presentation/providers/library_provider.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/glass_container.dart';
import 'package:procode_offline_audiobook_player/shared/models/bookmark.dart';
import 'package:go_router/go_router.dart';

class BookmarksScreen extends ConsumerWidget {
  final String bookId;

  const BookmarksScreen({
    Key? key,
    required this.bookId,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Dynamically fetch bookmarks from Hive database on screen mount
    Future.microtask(() => ref.read(bookmarksProvider.notifier).loadBookmarksForBook(bookId));

    final bookmarksList = ref.watch(bookmarksProvider);
    final bookmarksNotifier = ref.read(bookmarksProvider.notifier);
    final playbackState = ref.watch(playbackProvider);
    final playbackNotifier = ref.read(playbackProvider.notifier);
    final libraryState = ref.watch(libraryProvider);

    final book = libraryState.allBooks.firstWhere(
      (b) => b.id == bookId,
      orElse: () => libraryState.allBooks[0],
    );

    final bookmarkedItems = bookmarksNotifier.getBookmarksForBook(bookId);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => context.pop(),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Bookmarks',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              book.title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontSize: 12.0,
                  ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () {},
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppConstants.containerMargin),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppConstants.stackMd),

              // Add Bookmark Trigger Area
              GestureDetector(
                onTap: () {
                  final position = playbackState.currentBook?.id == bookId
                      ? playbackState.currentPosition
                      : Duration.zero;

                  _showAddBookmarkDialog(context, bookmarksNotifier, bookId, position);
                },
                child: GlassContainer(
                  borderRadius: 16.0,
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bookmark_add_rounded, color: AppTheme.primary),
                      const SizedBox(width: 10.0),
                      Text(
                        'Add Bookmark at Current Time',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppTheme.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: AppConstants.stackLg),

              // Title
              Text(
                'Saved Locations',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppTheme.outline,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.bold,
                    ),
              ),

              const SizedBox(height: AppConstants.stackMd),

              // List of Bookmarks
              Expanded(
                child: bookmarkedItems.isEmpty
                    ? _buildEmptyState(context)
                    : ListView.builder(
                        itemCount: bookmarkedItems.length,
                        itemBuilder: (context, index) {
                          final bookmark = bookmarkedItems[index];

                          // Estimate chapter based on position fraction
                          final chapterIdx = (bookmark.timestamp.inSeconds /
                                  (book.duration.inSeconds / book.chapters.length))
                              .floor()
                              .clamp(0, book.chapters.length - 1);

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: GestureDetector(
                              onTap: () {
                                // Select book if not loaded and seek to timestamp
                                if (playbackState.currentBook?.id != bookId) {
                                  playbackNotifier.selectBook(book);
                                }
                                playbackNotifier.seek(bookmark.timestamp);
                                // Navigate straight to Full Player
                                context.push('/player');
                              },
                              child: GlassContainer(
                                borderRadius: 16.0,
                                padding: const EdgeInsets.all(12.0),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Timestamp badge container
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
                                      decoration: BoxDecoration(
                                        color: AppTheme.surfaceContainerHigh,
                                        borderRadius: BorderRadius.circular(10.0),
                                      ),
                                      child: Column(
                                        children: [
                                          Text(
                                            'CH ${chapterIdx + 1}',
                                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                  fontSize: 9.0,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                          ),
                                          const SizedBox(height: 2.0),
                                          Text(
                                            TimeFormatter.formatShort(bookmark.timestamp),
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                                  color: AppTheme.primary,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 14.0,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16.0),
                                    // Note and info details
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            bookmark.note ?? 'No note added',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                                  color: bookmark.note == null
                                                      ? AppTheme.outline
                                                      : AppTheme.onSurface,
                                                  fontStyle: bookmark.note == null
                                                      ? FontStyle.italic
                                                      : FontStyle.normal,
                                                  fontSize: 14.0,
                                                ),
                                          ),
                                          const SizedBox(height: 6.0),
                                          Text(
                                            'Added: ${_getRelativeTime(bookmark.createdAt)}',
                                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                  fontSize: 9.5,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8.0),
                                    // Edit bookmark dialog
                                    PopupMenuButton<String>(
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                                      color: AppTheme.surfaceContainer,
                                      onSelected: (val) {
                                        if (val == 'edit') {
                                          _showEditBookmarkDialog(
                                              context, bookmarksNotifier, bookmark);
                                        } else if (val == 'delete') {
                                          bookmarksNotifier.deleteBookmark(bookmark.id);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Text('Edit Note'),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Text('Delete Location'),
                                        ),
                                      ],
                                      child: const Icon(Icons.more_vert_rounded, color: AppTheme.outline),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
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
            Icons.bookmark_outline_rounded,
            size: 72.0,
            color: AppTheme.outline.withOpacity(0.3),
          ),
          const SizedBox(height: 16.0),
          Text(
            'No bookmarks yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppTheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 8.0),
          const Text(
            'Save critical narration parts to jump back instantly',
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getRelativeTime(DateTime dateTime) {
    final diff = DateTime.now().difference(dateTime);
    if (diff.inDays > 30) {
      return 'over a month ago';
    } else if (diff.inDays >= 7) {
      return '${(diff.inDays / 7).floor()} week ago';
    } else if (diff.inDays > 0) {
      return '${diff.inDays} days ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} hours ago';
    } else {
      return 'just now';
    }
  }

  void _showAddBookmarkDialog(
      BuildContext context, BookmarksNotifier notifier, String bookId, Duration position) {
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
            hintText: 'Enter note description (optional)...',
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
            child: const Text('Save Bookmark', style: TextStyle(fontWeight: FontWeight.bold)),
            onPressed: () {
              notifier.addBookmark(bookId, position, textController.text.trim().isEmpty ? null : textController.text.trim());
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  void _showEditBookmarkDialog(
      BuildContext context, BookmarksNotifier notifier, Bookmark bookmark) {
    final textController = TextEditingController(text: bookmark.note);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.surfaceContainer,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.0)),
        title: const Text('Edit Bookmark Note', style: TextStyle(fontWeight: FontWeight.bold)),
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
            child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
            onPressed: () {
              notifier.editBookmarkNote(bookmark.id, textController.text.trim().isEmpty ? null : textController.text.trim());
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
