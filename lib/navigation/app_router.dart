import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:procode_offline_audiobook_player/features/onboarding/presentation/splash_screen.dart';
import 'package:procode_offline_audiobook_player/features/onboarding/presentation/onboarding_screen.dart';
import 'package:procode_offline_audiobook_player/navigation/shell_layout.dart';
import 'package:procode_offline_audiobook_player/features/home/presentation/home_screen.dart';
import 'package:procode_offline_audiobook_player/features/library/presentation/library_screen.dart';
import 'package:procode_offline_audiobook_player/features/library/presentation/audiobook_details_screen.dart';
import 'package:procode_offline_audiobook_player/features/bookmarks/presentation/bookmarks_screen.dart';
import 'package:procode_offline_audiobook_player/features/search/presentation/search_screen.dart';
import 'package:procode_offline_audiobook_player/features/settings/presentation/settings_screen.dart';
import 'package:procode_offline_audiobook_player/features/player/presentation/full_player_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'shell');

final appRouter = GoRouter(
  initialLocation: '/splash',
  navigatorKey: _rootNavigatorKey,
  routes: [
    // Splash route
    GoRoute(
      path: '/splash',
      builder: (context, state) => const SplashScreen(),
    ),
    // Onboarding route
    GoRoute(
      path: '/onboarding',
      builder: (context, state) => const OnboardingScreen(),
    ),
    // Shell Layout with persistent Bottom/Side menu + Glassmorphic Mini Player
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (context, state, child) {
        return ShellLayout(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HomeScreen(),
        ),
        GoRoute(
          path: '/library',
          builder: (context, state) => const LibraryScreen(),
        ),
        GoRoute(
          path: '/search',
          builder: (context, state) => const SearchScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
    // Audiobook Details Screen
    GoRoute(
      path: '/details/:id',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return CustomTransitionPage(
          key: state.pageKey,
          child: AudiobookDetailsScreen(bookId: id),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: animation.drive(
                Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeInOutCubic)),
              ),
              child: child,
            );
          },
        );
      },
    ),
    // Bookmarks Screen for Specific Audiobook
    GoRoute(
      path: '/bookmarks/:id',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        final id = state.pathParameters['id'] ?? '';
        return CustomTransitionPage(
          key: state.pageKey,
          child: BookmarksScreen(bookId: id),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: animation.drive(
                Tween<Offset>(
                  begin: const Offset(0.0, 1.0),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeInOutCubic)),
              ),
              child: child,
            );
          },
        );
      },
    ),
    // Full Player Screen (Modal popup style)
    GoRoute(
      path: '/player',
      parentNavigatorKey: _rootNavigatorKey,
      pageBuilder: (context, state) {
        return CustomTransitionPage(
          key: state.pageKey,
          child: const FullPlayerScreen(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: animation.drive(
                Tween<Offset>(
                  begin: const Offset(0.0, 1.0),
                  end: Offset.zero,
                ).chain(CurveTween(curve: Curves.easeInOutCubic)),
              ),
              child: child,
            );
          },
        );
      },
    ),
  ],
);
