import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:just_audio/just_audio.dart';

/// Custom [MediaControl] actions shown in the lock-screen / notification.
class AudioControls {
  static const rewind10 = MediaControl(
    androidIcon: 'drawable/ic_replay_10',
    label: 'Rewind 10s',
    action: MediaAction.rewind,
  );
  static const skipPrev = MediaControl(
    androidIcon: 'drawable/ic_skip_previous',
    label: 'Previous Chapter',
    action: MediaAction.skipToPrevious,
  );
  static const playControl = MediaControl(
    androidIcon: 'drawable/ic_play_arrow',
    label: 'Play',
    action: MediaAction.play,
  );
  static const pauseControl = MediaControl(
    androidIcon: 'drawable/ic_pause',
    label: 'Pause',
    action: MediaAction.pause,
  );
  static const skipNext = MediaControl(
    androidIcon: 'drawable/ic_skip_next',
    label: 'Next Chapter',
    action: MediaAction.skipToNext,
  );
  static const forward30 = MediaControl(
    androidIcon: 'drawable/ic_forward_30',
    label: 'Forward 30s',
    action: MediaAction.fastForward,
  );
  static const stopControl = MediaControl(
    androidIcon: 'drawable/ic_stop',
    label: 'Stop',
    action: MediaAction.stop,
  );
}

class AudiobookHandler extends BaseAudioHandler with SeekHandler {
  final AudioPlayer _player = AudioPlayer();

  AudiobookHandler() {
    _initAudioSession();
    _pipePlaybackEvents();
  }

  // ── Audio Session: interrupt & noise handling ────────────────────────────
  Future<void> _initAudioSession() async {
    final session = await AudioSession.instance;
    await session.configure(const AudioSessionConfiguration.music());

    // Pause when headphones are unplugged
    session.becomingNoisyEventStream.listen((_) => pause());

    // Handle phone calls / alarms (audio focus changes)
    session.interruptionEventStream.listen((event) {
      if (event.begin) {
        switch (event.type) {
          case AudioInterruptionType.duck:
            _player.setVolume(0.2);
            break;
          case AudioInterruptionType.pause:
          case AudioInterruptionType.unknown:
            pause();
            break;
        }
      } else {
        switch (event.type) {
          case AudioInterruptionType.duck:
            _player.setVolume(1.0);
            break;
          case AudioInterruptionType.pause:
            play();
            break;
          case AudioInterruptionType.unknown:
            break;
        }
      }
    });
  }

  // ── Pipe just_audio events → audio_service playback stream ───────────────
  void _pipePlaybackEvents() {
    _player.playbackEventStream.listen(
      (event) => playbackState.add(_buildState(event)),
      onError: (Object e) {
        playbackState.add(playbackState.value.copyWith(
          errorMessage: e.toString(),
        ));
      },
    );

    // Also react to playing/processingState changes independently so the
    // notification controls (Play ↔ Pause) flip immediately.
    _player.playerStateStream.listen((_) {
      playbackState.add(_buildState(
        PlaybackEvent(
          processingState: _player.processingState,
          updatePosition: _player.position,
          bufferedPosition: _player.bufferedPosition,
        ),
      ));
    });
  }

  // ── Load & play a local audiobook file ───────────────────────────────────
  Future<void> loadAudiobook(
    String fileUri,
    String title,
    String author,
    String coverPath,
    int lastPositionMs,
  ) async {
    // Push initial MediaItem immediately so the notification appears at once
    final initialItem = MediaItem(
      id: fileUri,
      album: 'ProCode Offline Audiobooks',
      title: title,
      artist: author,
      artUri: coverPath.startsWith('http')
          ? Uri.parse(coverPath)
          : Uri.file(coverPath),
      // Duration is null here — will be updated after setAudioSource resolves
    );
    mediaItem.add(initialItem);

    try {
      final duration = await _player.setAudioSource(
        AudioSource.uri(Uri.parse(fileUri)),
      );

      // Update the notification with the real duration once known
      mediaItem.add(initialItem.copyWith(duration: duration));

      // Resume from saved position
      if (lastPositionMs > 0) {
        await _player.seek(Duration(milliseconds: lastPositionMs));
      }
    } catch (e) {
      playbackState.add(playbackState.value.copyWith(
        errorMessage: 'Failed to load audio: $e',
      ));
    }
  }

  // ── BaseAudioHandler overrides ─────────────────────────────────────────────
  @override
  Future<void> play() => _player.play();

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> stop() async {
    await _player.stop();
    await super.stop(); // clears the media notification
  }

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  /// Called when the user taps ⏮ on the lock screen / notification.
  @override
  Future<void> skipToPrevious() async {
    final pos = _player.position;
    // If more than 5 s in: restart current track; else skip back 30 s
    if (pos.inSeconds > 5) {
      await _player.seek(Duration.zero);
    } else {
      final target = pos - const Duration(seconds: 30);
      await _player.seek(target < Duration.zero ? Duration.zero : target);
    }
  }

  /// Called when the user taps ⏭ on the lock screen / notification.
  @override
  Future<void> skipToNext() async {
    final current = _player.position;
    final duration = _player.duration ?? Duration.zero;
    final target = current + const Duration(seconds: 30);
    await _player.seek(target > duration ? duration : target);
  }

  /// Custom rewind action (⏪ button on lock screen).
  @override
  Future<void> rewind() async {
    final target = _player.position - const Duration(seconds: 10);
    await _player.seek(target < Duration.zero ? Duration.zero : target);
  }

  /// Custom fast-forward action (⏩ button on lock screen).
  @override
  Future<void> fastForward() async {
    final duration = _player.duration ?? Duration.zero;
    final target = _player.position + const Duration(seconds: 30);
    await _player.seek(target > duration ? duration : target);
  }

  // ── State → PlaybackState transformer ────────────────────────────────────
  PlaybackState _buildState(PlaybackEvent event) {
    final isPlaying = _player.playing;

    return PlaybackState(
      // Expanded notification: [⏪10] [⏮] [▶/⏸] [⏭] [⏩30]
      controls: [
        AudioControls.rewind10,
        AudioControls.skipPrev,
        isPlaying ? AudioControls.pauseControl : AudioControls.playControl,
        AudioControls.skipNext,
        AudioControls.forward30,
      ],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
        MediaAction.skipToPrevious,
        MediaAction.skipToNext,
        MediaAction.rewind,
        MediaAction.fastForward,
      },
      // Compact notification (3 slots): [⏪] [▶/⏸] [⏩]
      androidCompactActionIndices: const [0, 2, 4],
      processingState: const {
        ProcessingState.idle: AudioProcessingState.idle,
        ProcessingState.loading: AudioProcessingState.loading,
        ProcessingState.buffering: AudioProcessingState.buffering,
        ProcessingState.ready: AudioProcessingState.ready,
        ProcessingState.completed: AudioProcessingState.completed,
      }[_player.processingState]!,
      playing: isPlaying,
      updatePosition: _player.position,
      bufferedPosition: _player.bufferedPosition,
      speed: _player.speed,
      queueIndex: event.currentIndex,
    );
  }
}
