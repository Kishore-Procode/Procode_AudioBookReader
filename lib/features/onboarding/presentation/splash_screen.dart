import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/shared/providers/db_providers.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Allow the splash animation to play for 2.5 s, then route accordingly
    Future.delayed(const Duration(milliseconds: 2500), _navigate);
  }

  /// Check the Hive 'hasSeenOnboarding' flag.
  /// First launch → show onboarding; subsequent launches → go straight to '/'.
  void _navigate() {
    if (!mounted) return;

    bool hasSeenOnboarding = false;
    try {
      final hive = ref.read(hiveServiceProvider);
      hasSeenOnboarding =
          hive.getSetting('hasSeenOnboarding', defaultValue: false) as bool;

      // Mark onboarding as seen for future launches
      if (!hasSeenOnboarding) {
        hive.saveSetting('hasSeenOnboarding', true);
      }
    } catch (_) {
      // If Hive is unavailable just go home to avoid being stuck forever
      hasSeenOnboarding = true;
    }

    if (hasSeenOnboarding) {
      context.go('/');
    } else {
      context.go('/onboarding');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background soft violet radial glow
          Positioned(
            top: MediaQuery.of(context).size.height * 0.3,
            left: MediaQuery.of(context).size.width * 0.1,
            right: MediaQuery.of(context).size.width * 0.1,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    AppTheme.primary.withOpacity(0.12),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          // Main Centered Brand Content
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Icon
                Container(
                  padding: const EdgeInsets.all(24.0),
                  decoration: BoxDecoration(
                    color: AppTheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppTheme.primary.withOpacity(0.2),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppTheme.primary.withOpacity(0.15),
                        blurRadius: 32,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.headphones_rounded,
                    size: 72,
                    color: AppTheme.primary,
                  ),
                )
                    .animate()
                    .fade(duration: 800.ms, curve: Curves.easeOutCubic)
                    .scale(
                        begin: const Offset(0.7, 0.7),
                        duration: 800.ms,
                        curve: Curves.easeOutCubic)
                    .shimmer(
                        delay: 1000.ms,
                        duration: 1200.ms,
                        color: Colors.white24),

                const SizedBox(height: 24.0),
                // Title text
                Text(
                  'ProCode Audio',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                        fontStyle: FontStyle.italic,
                        fontWeight: FontWeight.bold,
                        letterSpacing: -1,
                      ),
                )
                    .animate()
                    .fade(delay: 400.ms, duration: 800.ms)
                    .slideY(
                        begin: 0.3,
                        end: 0.0,
                        delay: 400.ms,
                        duration: 800.ms,
                        curve: Curves.easeOutBack),

                const SizedBox(height: 8.0),
                // Subtitle
                Text(
                  'Your Immersive Digital Sanctuary',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppTheme.outline,
                        letterSpacing: 0.5,
                      ),
                ).animate().fade(delay: 800.ms, duration: 800.ms),
              ],
            ),
          ),
          // Loading indicator
          Positioned(
            bottom: 48,
            left: 0,
            right: 0,
            child: Center(
              child: const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppTheme.primary,
                ),
              ),
            ).animate().fade(delay: 1200.ms, duration: 600.ms),
          ),
        ],
      ),
    );
  }
}
