import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/utils/hijri_date.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:noor/features/prayer_times/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';

/// حالة تحميل أي شاشة تعتمد على الشبكة.
enum ViewStatus { initial, loading, ready, error }

/// يدير مواقيت اليوم والعدّ التنازلي للصلاة القادمة.
class PrayerTimesController extends ChangeNotifier {
  PrayerTimesController({
    required PrayerTimesRepository repository,
    required SettingsController settings,
    DateTime Function()? clock,
  })  : _repository = repository,
        _settings = settings,
        _clock = clock ?? DateTime.now;

  final PrayerTimesRepository _repository;
  final SettingsController _settings;

  /// مصدر الوقت الحالي؛ قابل للاستبدال في الاختبارات لتبقى اللقطات ثابتة.
  final DateTime Function() _clock;

  ViewStatus _status = ViewStatus.initial;
  PrayerSchedule? _today;
  PrayerSchedule? _tomorrow;
  String? _errorMessage;
  late DateTime _now = _clock();
  Timer? _ticker;
  String? _lastAnnouncedKey;

  /// يُنادى عندما يحين وقت صلاة والتطبيق مفتوح (لتشغيل الأذان).
  ValueChanged<PrayerEntry>? onPrayerDue;

  ViewStatus get status => _status;
  PrayerSchedule? get today => _today;
  PrayerSchedule? get tomorrow => _tomorrow;
  String? get errorMessage => _errorMessage;
  DateTime get now => _now;
  PrayerLocation get location => _settings.location;
  CalculationMethod get method => _settings.method;
  /// التاريخ الهجري من جدول أم القرى على الجهاز، مع تعديل المستخدم إن وُجد.
  String get hijriLabel {
    final PrayerSchedule? today = _today;
    if (today == null) {
      return '';
    }
    final HijriDate hijri = HijriDate.fromGregorian(
      today.date.add(Duration(days: _settings.hijriOffset)),
    );
    return '${ArabicFormatters.number(hijri.day)} ${hijri.monthName} '
        '${ArabicFormatters.number(hijri.year)} هـ';
  }

  /// هل جاءت مواقيت اليوم من حساب على الجهاز بدل الخدمة؟
  bool get isDeviceComputed => _today?.source == PrayerSource.device;

  /// الصلاة القادمة، ولو انتهى اليوم تُحسب من مواقيت الغد.
  PrayerEntry? get nextEntry {
    final PrayerEntry? todayNext = _today?.nextEntry(_now);
    if (todayNext != null) {
      return todayNext;
    }
    return _tomorrow?.entries.firstOrNull;
  }

  Duration get remaining {
    final PrayerEntry? entry = nextEntry;
    if (entry == null) {
      return Duration.zero;
    }
    final Duration difference = entry.time.difference(_now);
    return difference.isNegative ? Duration.zero : difference;
  }

  /// نسبة ما مضى بين الصلاة السابقة والقادمة (0 إلى 1).
  double get progressBetweenPrayers {
    final List<PrayerEntry> entries = _today?.entries ?? <PrayerEntry>[];
    final PrayerEntry? next = nextEntry;
    if (next == null || entries.isEmpty) {
      return 0;
    }
    PrayerEntry? previous;
    for (final PrayerEntry entry in entries) {
      if (entry.time.isBefore(next.time)) {
        previous = entry;
      }
    }
    if (previous == null) {
      return 0;
    }
    final int total = next.time.difference(previous.time).inSeconds;
    final int elapsed = _now.difference(previous.time).inSeconds;
    if (total <= 0) {
      return 0;
    }
    return (elapsed / total).clamp(0, 1);
  }

  /// اسم الوقت الحالي بين الصلوات، مثل «بعد المغرب».
  String get phaseLabel {
    final PrayerEntry? next = nextEntry;
    return next == null ? '' : 'متبقي على ${next.prayer.arabicLabel}';
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      final DateTime today = _clock();
      final List<PrayerSchedule> schedules = await Future.wait<PrayerSchedule>(
        <Future<PrayerSchedule>>[
          _repository.scheduleFor(
            date: today,
            location: _settings.location,
            method: _settings.method,
            coordinates: _settings.useLocation ? _settings.coordinates : null,
            school: _settings.asrSchool,
          ),
          _repository.scheduleFor(
            date: today.add(const Duration(days: 1)),
            location: _settings.location,
            method: _settings.method,
            coordinates: _settings.useLocation ? _settings.coordinates : null,
            school: _settings.asrSchool,
          ),
        ],
      );

      _today = schedules.first;
      _tomorrow = schedules.last;
      _status = ViewStatus.ready;
      _startTicker();
    } on Exception catch (error) {
      _status = ViewStatus.error;
      _errorMessage = _readableError(error);
    }

    notifyListeners();
  }

  /// إعادة التحميل بعد تغيير المدينة أو طريقة الحساب.
  Future<void> reloadForNewSettings() => load();

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      _now = _clock();
      _checkPrayerDue();
      notifyListeners();
    });
  }

  /// يطلق تنبيهًا مرة واحدة عند دخول وقت الصلاة والتطبيق مفتوح.
  void _checkPrayerDue() {
    final PrayerEntry? entry = nextEntry;
    if (entry == null) {
      return;
    }
    final String key =
        '${entry.prayer.name}-${entry.time.toIso8601String()}';
    if (key == _lastAnnouncedKey) {
      return;
    }
    if (!_now.isBefore(entry.time) &&
        _now.difference(entry.time) < const Duration(minutes: 1)) {
      _lastAnnouncedKey = key;
      onPrayerDue?.call(entry);
    }
  }

  String _readableError(Object error) {
    final String message = error.toString();
    return message.replaceFirst('ApiException: ', '');
  }

  String get formattedDate =>
      '${ArabicFormatters.weekday(_now)}، ${ArabicFormatters.gregorianDate(_now)}';

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
