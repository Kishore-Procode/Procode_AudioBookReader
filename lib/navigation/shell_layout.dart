import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/core/constants/app_constants.dart';
import 'package:procode_offline_audiobook_player/features/player/presentation/providers/playback_provider.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/glass_container.dart';
import 'package:go_router/go_router.dart';

class ShellLayout extends ConsumerWidget {
  final Widget child;

  const ShellLayout({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 768;

    return Scaffold(
      body: Row(
        children: [
          // Sidebar menu for desktop/tablets
          if (isDesktop) const _DesktopSidebar(),
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: EdgeInsets.only(
                      bottom: isDesktop ? 88.0 : 152.0, // accounting for miniplayer & bottom nav
                    ),
                    child: child,
                  ),
                ),
                // Persistent Floating Mini-Player
                Positioned(
                  left: AppConstants.containerMargin,
                  right: AppConstants.containerMargin,
                  bottom: isDesktop ? 16.0 : 80.0, // slides above bottom nav on mobile
                  child: const _MiniPlayer(),
                ),
                // Bottom navigation bar for mobile
                if (!isDesktop) const Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _MobileBottomNav(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniPlayer extends ConsumerWidget {
  const _MiniPlayer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playbackState = ref.watch(playbackProvider);
    final book = playbackState.currentBook;

    if (book == null) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => context.push('/player'),
      child: GlassContainer(
        borderRadius: 20.0,
        padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
        shadow: AppConstants.primaryGlow(AppTheme.primary),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // Cover art
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8.0),
                    border: Border.all(color: Colors.white12, width: 1),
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
                const SizedBox(width: 12.0),
                // Text details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 14.0,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        'Narrated by ${book.narrator}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 11.0,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8.0),
                // Action Play/Pause
                IconButton(
                  icon: Icon(
                    playbackState.isPlaying
                        ? Icons.pause_circle_filled_rounded
                        : Icons.play_circle_filled_rounded,
                    size: 38.0,
                    color: AppTheme.primary,
                  ),
                  onPressed: () {
                    ref.read(playbackProvider.notifier).togglePlay();
                  },
                ),
                // Fast forward 30 sec
                IconButton(
                  icon: const Icon(
                    Icons.forward_30_rounded,
                    size: 24.0,
                    color: AppTheme.onSurface,
                  ),
                  onPressed: () {
                    ref.read(playbackProvider.notifier).skipForward(30);
                  },
                ),
              ],
            ),
            const SizedBox(height: 6.0),
            // Progress Track Line
            ClipRRect(
              borderRadius: BorderRadius.circular(2.0),
              child: LinearProgressIndicator(
                value: book.duration.inSeconds > 0
                    ? playbackState.currentPosition.inSeconds / book.duration.inSeconds
                    : 0.0,
                minHeight: 2.5,
                backgroundColor: Colors.white10,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileBottomNav extends StatelessWidget {
  const _MobileBottomNav({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final GoRouterState routerState = GoRouterState.of(context);
    final String currentLoc = routerState.uri.path;

    return GlassContainer(
      borderRadius: 0,
      width: double.infinity,
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildNavItem(context, Icons.home_rounded, 'Home', '/', currentLoc == '/'),
          _buildNavItem(context, Icons.library_books_rounded, 'Library', '/library', currentLoc == '/library'),
          _buildNavItem(context, Icons.search_rounded, 'Search', '/search', currentLoc == '/search'),
          _buildNavItem(context, Icons.settings_rounded, 'Settings', '/settings', currentLoc == '/settings'),
        ],
      ),
    );
  }

  Widget _buildNavItem(
      BuildContext context, IconData icon, String label, String route, bool isActive) {
    return GestureDetector(
      onTap: () => context.go(route),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            color: isActive ? AppTheme.primary : AppTheme.outline,
            size: isActive ? 28 : 24,
          ),
          const SizedBox(height: 4.0),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: isActive ? AppTheme.primary : AppTheme.outline,
                  fontSize: 10,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                ),
          ),
        ],
      ),
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  const _DesktopSidebar({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final GoRouterState routerState = GoRouterState.of(context);
    final String currentLoc = routerState.uri.path;

    return Container(
      width: 240,
      height: double.infinity,
      color: Colors.black,
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Logo Area
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppTheme.primary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.headphones_rounded,
                  color: AppTheme.onPrimary,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10.0),
              Text(
                'ProCode Audio',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primary,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 48.0),
          // Sidebar Nav links
          _buildSidebarItem(context, Icons.home_rounded, 'Home', '/', currentLoc == '/'),
          const SizedBox(height: 20.0),
          _buildSidebarItem(
              context, Icons.library_books_rounded, 'Library', '/library', currentLoc == '/library'),
          const SizedBox(height: 20.0),
          _buildSidebarItem(context, Icons.search_rounded, 'Explore', '/search', currentLoc == '/search'),
          const SizedBox(height: 20.0),
          _buildSidebarItem(context, Icons.settings_rounded, 'Settings', '/settings', currentLoc == '/settings'),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
      BuildContext context, IconData icon, String label, String route, bool isActive) {
    return GestureDetector(
      onTap: () => context.go(route),
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Icon(
            icon,
            color: isActive ? AppTheme.primary : AppTheme.outline,
            size: 24.0,
          ),
          const SizedBox(width: 16.0),
          Text(
            label,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: isActive ? AppTheme.primary : AppTheme.outline,
                  fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                ),
          ),
        ],
      ),
    );
  }
}
