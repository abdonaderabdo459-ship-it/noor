import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:noor/features/recitation/data/services/recitation_storage_service.dart';
import 'package:noor/features/recitation/domain/entities/recording.dart';
import 'package:record/record.dart';

/// حالة تسجيل التلاوة: التسجيل، القائمة، والتشغيل.
class RecitationController extends ChangeNotifier {
  RecitationController({RecitationStorageService? storage})
      : _storage = storage ?? const RecitationStorageService();

  final RecitationStorageService _storage;

  AudioRecorder? _recorder;
  AudioPlayer? _player;
  StreamSubscription<PlayerState>? _playerSub;
  Timer? _ticker;

  List<Recording> _recordings = <Recording>[];
  bool _recording = false;
  bool _permissionDenied = false;
  Duration _elapsed = Duration.zero;
  String? _playingPath;
  String? _error;

  List<Recording> get recordings => _recordings;
  bool get isRecording => _recording;
  bool get permissionDenied => _permissionDenied;
  Duration get elapsed => _elapsed;
  String? get playingPath => _playingPath;
  String? get error => _error;

  Future<void> load() async {
    try {
      _recordings = await _storage.list();
      notifyListeners();
    } on Object catch (error) {
      _error = '$error';
      notifyListeners();
    }
  }

  Future<void> start() async {
    _error = null;
    final AudioRecorder recorder = _recorder ??= AudioRecorder();
    try {
      final bool allowed = await recorder.hasPermission();
      if (!allowed) {
        _permissionDenied = true;
        notifyListeners();
        return;
      }
      await stopPlayback();
      final String path = await _storage.newRecordingPath();
      await recorder.start(
        const RecordConfig(
          encoder: AudioEncoder.aacLc,
          bitRate: 96000,
          sampleRate: 44100,
          numChannels: 1,
        ),
        path: path,
      );
      _recording = true;
      _elapsed = Duration.zero;
      _ticker?.cancel();
      _ticker = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
        _elapsed += const Duration(seconds: 1);
        notifyListeners();
      });
      notifyListeners();
    } on Object catch (error) {
      _error = '$error';
      _recording = false;
      notifyListeners();
    }
  }

  Future<void> stop() async {
    _ticker?.cancel();
    _ticker = null;
    try {
      await _recorder?.stop();
    } on Object catch (error) {
      _error = '$error';
    }
    _recording = false;
    notifyListeners();
    await load();
  }

  Future<void> togglePlayback(Recording recording) async {
    if (_playingPath == recording.path) {
      await stopPlayback();
      return;
    }
    final AudioPlayer player = _player ??= AudioPlayer();
    _playerSub ??= player.playerStateStream.listen((PlayerState state) {
      if (state.processingState == ProcessingState.completed) {
        _playingPath = null;
        notifyListeners();
      }
    });
    try {
      await player.setFilePath(recording.path);
      await player.play();
      _playingPath = recording.path;
      notifyListeners();
    } on Object catch (error) {
      _error = '$error';
      notifyListeners();
    }
  }

  Future<void> stopPlayback() async {
    if (_player != null) {
      await _player!.stop();
    }
    if (_playingPath != null) {
      _playingPath = null;
      notifyListeners();
    }
  }

  Future<void> delete(Recording recording) async {
    if (_playingPath == recording.path) {
      await stopPlayback();
    }
    await _storage.delete(recording);
    await load();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _playerSub?.cancel();
    _player?.dispose();
    _recorder?.dispose();
    super.dispose();
  }
}
