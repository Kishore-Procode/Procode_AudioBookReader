import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:audio_service/audio_service.dart';
import 'package:procode_offline_audiobook_player/shared/models/audiobook.dart';
import 'package:procode_offline_audiobook_player/shared/providers/db_providers.dart';
import 'package:procode_offline_audiobook_player/features/library/presentation/providers/library_provider.dart';

class PlaybackState {
  final Audiobook? currentBook;
  final bool isPlaying;
  final Duration currentPosition;
  final double speed;
  final Duration? sleepTimerDuration;
  final int currentChapterIndex;
  final String? errorMessage;

  PlaybackState({
    this.currentBook,
    this.isPlaying = false,
    this.currentPosition = Duration.zero,
    this.speed = 1.0,
    this.sleepTimerDuration,
    this.currentChapterIndex = 0,
    this.errorMessage,
  });

  PlaybackState copyWith({
    Audiobook? currentBook,
    bool? isPlaying,
    Duration? currentPosition,
    double? speed,
    Duration? sleepTimerDuration,
    bool clearSleepTimer = false,
    int? currentChapterIndex,
    String? errorMessage,
    bool clearError = false,
  }) {
    return PlaybackState(
      currentBook: currentBook ?? this.currentBook,
      isPlaying: isPlaying ?? this.isPlaying,
      currentPosition: currentPosition ?? this.currentPosition,
      speed: speed ?? this.speed,
      sleepTimerDuration:
          clearSleepTimer ? null : (sleepTimerDuration ?? this.sleepTimerDuration),
      currentChapterIndex: currentChapterIndex ?? this.currentChapterIndex,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class PlaybackNotifier extends StateNotifier<PlaybackState> {
  final Ref _ref;
  StreamSubscription? _positionSubscription;
  StreamSubscription? _playerStateSubscription;
  StreamSubscription? _mediaItemSubscription;
  Timer? _dbSaveTimer;
  Timer? _sleepCountdownTimer;

  PlaybackNotifier(this._ref) : super(PlaybackState()) {
    _listenToAudioHandler();
    _startDbAutoSaveTimer();
  }

  // --- Listen to Background Audio Service Streams ---
  void _listenToAudioHandler() {
    final handler = _ref.read(audioHandlerProvider);

    // 1. Sync Active MediaItem Details
    _mediaItemSubscription = handler.mediaItem.listen((item) {
      if (item == null) return;
      final books = _ref.read(libraryProvider).allBooks;
      final book = books.firstWhere((b) => b.id == item.id, orElse: () => books[0]);
      
      state = state.copyWith(
        currentBook: book,
        currentChapterIndex: _estimateChapterIndex(book, state.currentPosition),
      );
    });

    // 2. Sync Playback State (Playing, Speed, Buffering)
    _playerStateSubscription = handler.playbackState.listen((pState) {
      state = state.copyWith(
        isPlaying: pState.playing,
        speed: pState.speed,
        currentPosition: pState.updatePosition,
        errorMessage: pState.errorMessage,
      );
      if (state.currentBook != null) {
        state = state.copyWith(
          currentChapterIndex: _estimateChapterIndex(state.currentBook!, pState.updatePosition),
        );
      }
    });

    // 3. Periodic Position tracker
    _positionSubscription = AudioService.position.listen((pos) {
      state = state.copyWith(currentPosition: pos);
      if (state.currentBook != null) {
        state = state.copyWith(
          currentChapterIndex: _estimateChapterIndex(state.currentBook!, pos),
        );
      }
    });
  }

  // --- Periodic Storage Auto-Save Strategy ---
  void _startDbAutoSaveTimer() {
    _dbSaveTimer = Timer.periodic(const Duration(seconds: 5), (_) {
      if (state.currentBook != null && state.isPlaying) {
        final repo = _ref.read(audiobookRepositoryProvider);
        repo.savePlaybackPosition(state.currentBook!.id, state.currentPosition);
        
        // Push update to the active library provider lists
        _ref.read(libraryProvider.notifier).updateLocalBookProgress(
              state.currentBook!.id,
              state.currentPosition,
            );
      }
    });
  }

  int _estimateChapterIndex(Audiobook book, Duration position) {
    if (book.chapters.isEmpty) return 0;
    final totalSec = book.duration.inSeconds;
    if (totalSec == 0) return 0;
    final posSec = position.inSeconds;
    final chapterFraction = totalSec / book.chapters.length;
    final estimated = (posSec / chapterFraction).floor();
    return estimated.clamp(0, book.chapters.length - 1);
  }

  // --- Global Playback Action Controllers ---
  Future<void> selectBook(Audiobook book) async {
    final handler = _ref.read(audioHandlerProvider);
    state = state.copyWith(currentBook: book, currentPosition: book.lastPosition);

    await handler.loadAudiobook(
      book.id,
      book.title,
      book.author,
      book.coverUrl,
      book.lastPosition.inMilliseconds,
    );
    await handler.play();
  }

  Future<void> togglePlay() async {
    if (state.currentBook == null) return;
    final handler = _ref.read(audioHandlerProvider);
    if (state.isPlaying) {
      await handler.pause();
    } else {
      await handler.play();
    }
  }

  Future<void> seek(Duration position) async {
    if (state.currentBook == null) return;
    final handler = _ref.read(audioHandlerProvider);
    final targetPosition = position.clamp(Duration.zero, state.currentBook!.duration);
    await handler.seek(targetPosition);
    state = state.copyWith(currentPosition: targetPosition);
  }

  Future<void> setSpeed(double speed) async {
    final handler = _ref.read(audioHandlerProvider);
    await handler.setSpeed(speed);
    state = state.copyWith(speed: speed);
  }

  void skipForward(int seconds) {
    seek(state.currentPosition + Duration(seconds: seconds));
  }

  void skipBackward(int seconds) {
    seek(state.currentPosition - Duration(seconds: seconds));
  }

  void skipToChapter(int chapterIndex) {
    if (state.currentBook == null) return;
    final index = chapterIndex.clamp(0, state.currentBook!.chapters.length - 1);
    final totalSec = state.currentBook!.duration.inSeconds;
    final chapterFraction = totalSec / state.currentBook!.chapters.length;
    final targetSec = (index * chapterFraction).floor();
    
    state = state.copyWith(currentChapterIndex: index);
    seek(Duration(seconds: targetSec));
  }

  // --- Sleep Countdown Timers ---
  void setSleepTimer(Duration duration) {
    _sleepCountdownTimer?.cancel();
    state = state.copyWith(sleepTimerDuration: duration);

    _sleepCountdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (state.sleepTimerDuration == null) {
        timer.cancel();
        return;
      }
      final remaining = state.sleepTimerDuration! - const Duration(seconds: 1);
      if (remaining.inSeconds <= 0) {
        timer.cancel();
        _ref.read(audioHandlerProvider).pause();
        state = state.copyWith(
          isPlaying: false,
          clearSleepTimer: true,
        );
      } else {
        state = state.copyWith(sleepTimerDuration: remaining);
      }
    });
  }

  void cancelSleepTimer() {
    _sleepCountdownTimer?.cancel();
    state = state.copyWith(clearSleepTimer: true);
  }

  @override
  void dispose() {
    _mediaItemSubscription?.cancel();
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _dbSaveTimer?.cancel();
    _sleepCountdownTimer?.cancel();
    super.dispose();
  }
}

final playbackProvider = StateNotifierProvider<PlaybackNotifier, PlaybackState>((ref) {
  return PlaybackNotifier(ref);
});

extension DurationComparison on Duration {
  Duration clamp(Duration min, Duration max) {
    if (this < min) return min;
    if (this > max) return max;
    return this;
  }
}
