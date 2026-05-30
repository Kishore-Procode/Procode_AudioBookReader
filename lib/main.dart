import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import 'package:procode_offline_audiobook_player/core/theme/app_theme.dart';
import 'package:procode_offline_audiobook_player/database/hive_service.dart';
import 'package:procode_offline_audiobook_player/services/audio_handler.dart';
import 'package:procode_offline_audiobook_player/shared/providers/db_providers.dart';
import 'package:procode_offline_audiobook_player/navigation/app_router.dart';
import 'package:procode_offline_audiobook_player/features/settings/presentation/providers/settings_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final hiveService = HiveService();
  late AudiobookHandler audioHandler;

  // 1. Initialize SQLite-equivalent persistent local Hive Database with graceful fallback
  try {
    await hiveService.init();
  } catch (e) {
    debugPrint('Hive Local Database failed to initialize: $e');
  }

  // 2. Initialize Foreground Playback Service with customizable notifications & fallback
  try {
    audioHandler = (await AudioService.init(
      builder: () => AudiobookHandler(),
      config: const AudioServiceConfig(
        androidNotificationChannelId: 'com.procode.audiobooks.channel.audio',
        androidNotificationChannelName: 'Audiobook Playback',
        androidNotificationOngoing: true, // keeps notification persistent always
        androidShowNotificationBadge: true,
        androidNotificationClickStartsActivity: true,
      ),
    )) as AudiobookHandler;
  } catch (e) {
    debugPrint('Background AudioService failed to initialize: $e');
    // Supply localized fallback handler configuration if background thread launch is blocked
    audioHandler = AudiobookHandler();
  }

  runApp(
    ProviderScope(
      overrides: [
        hiveServiceProvider.overrideWithValue(hiveService),
        audioHandlerProvider.overrideWithValue(audioHandler),
      ],
      child: const ProCodeAudioApp(),
    ),
  );
}

/// Root app widget — watches [settingsProvider] so Dark Mode and OLED Black
/// theme toggles instantly rebuild the entire MaterialApp theme.
class ProCodeAudioApp extends ConsumerWidget {
  const ProCodeAudioApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch settings so any theme toggle triggers a full theme rebuild
    final settings = ref.watch(settingsProvider);

    return MaterialApp.router(
      title: 'ProCode Offline Audiobook Player',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.themeFor(
        isDarkMode: settings.isDarkMode,
        isOledMode: settings.isOledMode,
      ),
      routerConfig: appRouter,
    );
  }
}
