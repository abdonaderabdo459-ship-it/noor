import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:noor/core/constants/app_constants.dart';
import 'package:noor/core/storage/local_store.dart';

/// ذكر جاهز في السبحة.
class TasbeehPreset {
  const TasbeehPreset({required this.text, required this.target});

  final String text;
  final int target;
}

const List<TasbeehPreset> kTasbeehPresets = <TasbeehPreset>[
  TasbeehPreset(text: 'سُبْحَانَ اللهِ', target: 33),
  TasbeehPreset(text: 'الْحَمْدُ لِلهِ', target: 33),
  TasbeehPreset(text: 'اللهُ أَكْبَرُ', target: 34),
  TasbeehPreset(text: 'لَا إِلَهَ إِلَّا اللهُ', target: 100),
  TasbeehPreset(text: 'أَسْتَغْفِرُ اللهَ', target: 100),
  TasbeehPreset(text: 'الصَّلَاةُ عَلَى النَّبِيِّ', target: 100),
];

/// عدّاد السبحة: الذكر الحالي، العدد، والهدف اليومي.
class TasbeehController extends ChangeNotifier {
  TasbeehController(this._store, {DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    _restore();
  }

  final LocalStore _store;

  /// مصدر الوقت؛ يُستبدل في الاختبارات.
  final DateTime Function() _clock;

  int _presetIndex = 0;
  int _count = 0;
  int _target = kTasbeehPresets.first.target;
  int _dailyCount = 0;
  String _storedDate = '';

  TasbeehPreset get preset => kTasbeehPresets[_presetIndex];
  int get count => _count;
  int get target => _target;
  int get dailyCount => _dailyCount;
  double get progress => _target == 0 ? 0 : (_count / _target).clamp(0, 1);

  void _restore() {
    _presetIndex = _store.readInt(AppConstants.keyTasbeehPreset).clamp(
      0,
      kTasbeehPresets.length - 1,
    );
    _target = _store.readInt(
      AppConstants.keyTasbeehTarget,
      fallback: kTasbeehPresets[_presetIndex].target,
    );
    final String today = _today();
    _storedDate = _store.readString(AppConstants.keyTasbeehDailyDate) ?? '';
    _dailyCount = _storedDate == today
        ? _store.readInt(AppConstants.keyTasbeehDailyCount)
        : 0;
  }

  void selectPreset(int index) {
    _presetIndex = index;
    _count = 0;
    _target = kTasbeehPresets[index].target;
    notifyListeners();
    _store.writeInt(AppConstants.keyTasbeehPreset, index);
    _store.writeInt(AppConstants.keyTasbeehTarget, _target);
  }

  void setTarget(int target) {
    _target = target;
    notifyListeners();
    _store.writeInt(AppConstants.keyTasbeehTarget, target);
  }

  void increment() {
    _rollDayIfNeeded();
    _count++;
    _dailyCount++;
    HapticFeedback.lightImpact();
    notifyListeners();
    _store.writeInt(AppConstants.keyTasbeehDailyCount, _dailyCount);
    _store.writeString(
      AppConstants.keyTasbeehDailyDate,
      _today(),
    );
  }

  /// يصفّر عدّاد اليوم إن تغيّر التاريخ والتطبيق مفتوح.
  void _rollDayIfNeeded() {
    final String today = _today();
    if (_storedDate == today) {
      return;
    }
    _storedDate = today;
    _dailyCount = 0;
  }

  String _today() => _clock().toIso8601String().substring(0, 10);

  void reset() {
    _count = 0;
    notifyListeners();
  }
}
