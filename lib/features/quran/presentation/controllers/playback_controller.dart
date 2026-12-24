import 'package:flutter/foundation.dart';
import 'package:noor/features/quran/domain/entities/reciter.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';

/// حالة التشغيل الحالية كما تعرضها الواجهة.
class PlaybackState {
  const PlaybackState({
    this.surah,
    this.reciter,
    this.playing = false,
    this.loading = false,
    this.position = Duration.zero,
    this.duration = Duration.zero,
  });

  final Surah? surah;
  final Reciter? reciter;
  final bool playing;
  final bool loading;
  final Duration position;
  final Duration duration;

  bool get hasTrack => surah != null;

  PlaybackState copyWith({
    Surah? surah,
    Reciter? reciter,
    bool? playing,
    bool? loading,
    Duration? position,
    Duration? duration,
  }) =>
      PlaybackState(
        surah: surah ?? this.surah,
        reciter: reciter ?? this.reciter,
        playing: playing ?? this.playing,
        loading: loading ?? this.loading,
        position: position ?? this.position,
        duration: duration ?? this.duration,
      );
}

/// عقد مشغّل الصوت حتى تبقى الواجهة مستقلة عن مكتبة التشغيل.
abstract class PlaybackController extends ChangeNotifier {
  PlaybackState get state;

  /// ينفّذ عند انتهاء السورة ليتيح الانتقال للسورة التالية.
  VoidCallback? onCompleted;

  Future<void> play({
    required Surah surah,
    required Reciter reciter,
    String? localPath,
  });

  Future<void> toggle();

  Future<void> seek(Duration position);

  Future<void> stop();
}
