import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:noor/features/quran/domain/entities/reciter.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';
import 'package:noor/features/quran/presentation/controllers/playback_controller.dart';

/// تنفيذ [PlaybackController] باستخدام مكتبة just_audio.
class JustAudioPlaybackController extends PlaybackController {
  JustAudioPlaybackController() {
    _player.playerStateStream.listen((PlayerState playerState) {
      if (playerState.processingState == ProcessingState.completed) {
        _state = _state.copyWith(playing: false, position: _state.duration);
        notifyListeners();
        onCompleted?.call();
      }
    });
    _player.positionStream.listen((Duration position) {
      _state = _state.copyWith(position: position);
      notifyListeners();
    });
    _player.durationStream.listen((Duration? duration) {
      if (duration != null) {
        _state = _state.copyWith(duration: duration);
        notifyListeners();
      }
    });
  }

  final AudioPlayer _player = AudioPlayer();
  PlaybackState _state = const PlaybackState();

  @override
  PlaybackState get state => _state;

  @override
  Future<void> play({
    required Surah surah,
    required Reciter reciter,
    String? localPath,
  }) async {
    _state = PlaybackState(
      surah: surah,
      reciter: reciter,
      loading: true,
      playing: false,
    );
    notifyListeners();

    try {
      if (localPath != null) {
        await _player.setFilePath(localPath);
      } else {
        await _player.setUrl(reciter.audioUrlFor(surah.number));
      }
      await _player.play();
      _state = _state.copyWith(loading: false, playing: true);
    } on Exception catch (error) {
      debugPrint('تعذّر تشغيل السورة: $error');
      _state = _state.copyWith(loading: false, playing: false);
    }
    notifyListeners();
  }

  @override
  Future<void> toggle() async {
    if (_state.playing) {
      await _player.pause();
      _state = _state.copyWith(playing: false);
    } else if (_state.hasTrack) {
      await _player.play();
      _state = _state.copyWith(playing: true);
    }
    notifyListeners();
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
    _state = _state.copyWith(position: position);
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    _state = const PlaybackState();
    notifyListeners();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }
}
