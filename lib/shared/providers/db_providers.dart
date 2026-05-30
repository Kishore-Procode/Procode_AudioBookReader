import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:procode_offline_audiobook_player/database/hive_service.dart';
import 'package:procode_offline_audiobook_player/repositories/audiobook_repository.dart';
import 'package:procode_offline_audiobook_player/services/audio_handler.dart';

// Persistent Database Provider
final hiveServiceProvider = Provider<HiveService>((ref) {
  throw UnimplementedError('HiveService must be initialized in main() and overridden');
});

// Data Repository Provider
final audiobookRepositoryProvider = Provider<AudiobookRepository>((ref) {
  final hive = ref.watch(hiveServiceProvider);
  return AudiobookRepository(hive);
});

// Global background audio handler
final audioHandlerProvider = Provider<AudiobookHandler>((ref) {
  throw UnimplementedError('AudiobookHandler must be initialized in main() and overridden');
});
