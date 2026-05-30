import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/core/constants/app_constants.dart';
import 'package:procode_offline_audiobook_player/shared/providers/db_providers.dart';
import 'package:procode_offline_audiobook_player/shared/widgets/glass_container.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPageIndex = 0;

  final List<OnboardingPageData> _pages = [
    OnboardingPageData(
      icon: Icons.dark_mode_rounded,
      title: 'Obsidian Sanctuary',
      description:
          'Step into a dark-first environment tailored for deep intellectual focus and night listening. True black screens optimize battery while preventing eye strain.',
      glowColor: AppTheme.primary,
    ),
    OnboardingPageData(
      icon: Icons.download_done_rounded,
      title: 'Lossless Offline Studio',
      description:
          'Fully localized metadata, custom bookmarks, and high-fidelity simulated playback that runs anywhere, anytime, without using cellular data.',
      glowColor: AppTheme.secondary,
    ),
    OnboardingPageData(
      icon: Icons.timer_rounded,
      title: 'Narration Master',
      description:
          'Control narration playback with intelligent sleep timers, seek timelines, bookmarks with custom notes, and customized narration speeds.',
      glowColor: AppTheme.primary,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Dynamic Floating glow sphere that shifts colors based on active slide
          AnimatedPositioned(
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOutCubic,
            top: size.height * 0.15,
            left: _currentPageIndex == 0
                ? -50
                : _currentPageIndex == 1
                    ? size.width * 0.3
                    : size.width * 0.6,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              width: 250,
              height: 250,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    _pages[_currentPageIndex].glowColor.withOpacity(0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
          
          // Page View containing visual slides
          PageView.builder(
            controller: _pageController,
            onPageChanged: (idx) {
              setState(() {
                _currentPageIndex = idx;
              });
            },
            itemCount: _pages.length,
            itemBuilder: (context, idx) {
              final page = _pages[idx];
              return Padding(
                padding: const EdgeInsets.all(AppConstants.containerMargin),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Glassmorphic Illustration Card
                    GlassContainer(
                      borderRadius: 32.0,
                      width: size.width * 0.75,
                      height: size.width * 0.75,
                      padding: const EdgeInsets.all(32.0),
                      shadow: AppConstants.primaryGlow(page.glowColor),
                      child: Center(
                        child: Icon(
                          page.icon,
                          size: 110,
                          color: page.glowColor,
                        )
                            .animate(target: _currentPageIndex == idx ? 1.0 : 0.0)
                            .scale(begin: const Offset(0.7, 0.7), duration: 600.ms, curve: Curves.easeOutBack)
                            .rotate(begin: -0.1, end: 0, duration: 600.ms),
                      ),
                    ),
                    const SizedBox(height: 56.0),
                    // Title
                    Text(
                      page.title,
                      style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                            letterSpacing: -0.5,
                          ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16.0),
                    // Description
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        page.description,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              color: AppTheme.onSurfaceVariant,
                              height: 1.5,
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          // Navigation Bottom Bar
          Positioned(
            left: AppConstants.containerMargin,
            right: AppConstants.containerMargin,
            bottom: AppConstants.containerMargin * 1.5,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Skip Button
                TextButton(
                  onPressed: () {
                    try {
                      ref.read(hiveServiceProvider).saveSetting('hasSeenOnboarding', true);
                    } catch (_) {}
                    context.go('/');
                  },
                  child: Text(
                    'Skip',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.outline,
                        ),
                  ),
                ),
                // Indicator dots
                Row(
                  children: List.generate(_pages.length, (idx) {
                    final isActive = _currentPageIndex == idx;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4.0),
                      width: isActive ? 24.0 : 8.0,
                      height: 8.0,
                      decoration: BoxDecoration(
                        color: isActive ? AppTheme.primary : AppTheme.outlineVariant,
                        borderRadius: BorderRadius.circular(4.0),
                      ),
                    );
                  }),
                ),
                // Next/Submit Primary Button
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primary,
                    foregroundColor: AppTheme.onPrimary,
                    padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 14.0),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.0),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    if (_currentPageIndex < _pages.length - 1) {
                      _pageController.nextPage(
                        duration: const Duration(milliseconds: 500),
                        curve: Curves.easeInOutCubic,
                      );
                    } else {
                      try {
                        ref.read(hiveServiceProvider).saveSetting('hasSeenOnboarding', true);
                      } catch (_) {}
                      context.go('/');
                    }
                  },
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _currentPageIndex == _pages.length - 1 ? 'Enter' : 'Next',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              color: AppTheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(width: 8.0),
                      const Icon(Icons.arrow_forward_rounded, size: 18.0),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class OnboardingPageData {
  final IconData icon;
  final String title;
  final String description;
  final Color glowColor;

  OnboardingPageData({
    required this.icon,
    required this.title,
    required this.description,
    required this.glowColor,
  });
}
