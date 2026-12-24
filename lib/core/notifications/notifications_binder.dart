import 'package:flutter/foundation.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/core/notifications/notification_service.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:timezone/timezone.dart' as tz;

/// يربط الإعدادات بمواقيت الصلاة ويجدول الإشعارات كلما تغيّر شيء.
class NotificationsBinder {
  NotificationsBinder({
    required this.service,
    required this.settings,
    required this.prayerTimes,
  });

  final NotificationService service;
  final SettingsController settings;
  final PrayerTimesController prayerTimes;

  bool _started = false;
  bool _syncing = false;
  String? _lastSignature;

  Future<void> start() async {
    if (_started) {
      return;
    }
    _started = true;
    await service.init();
    await _setLocalTimeZone();
    await service.requestPermissions();
    settings.addListener(_onChanged);
    prayerTimes.addListener(_onChanged);
    await sync();
  }

  void _onChanged() {
    // المواقيت تُحدّث كل ثانية؛ لا نعيد الجدولة إلا إذا تغيّر ما يهم فعلًا.
    final String signature = _signature();
    if (signature == _lastSignature) {
      return;
    }
    _lastSignature = signature;
    sync();
  }

  String _signature() {
    final PrayerSchedule? today = prayerTimes.today;
    return <String>[
      today?.date.toIso8601String() ?? '-',
      settings.muezzin.id,
      settings.adhanEnabled.toString(),
      settings.salawatEnabled.toString(),
      settings.salawatMinutes.toString(),
      settings.accent.name,
    ].join('|');
  }

  Future<void> sync() async {
    if (_syncing) {
      return;
    }
    _syncing = true;
    try {
      await service.cancelAll();
      final bool exactAllowed = await service.canScheduleExactAlarms();
      settings.setExactAlarmsAllowed(exactAllowed);
      final int accent = settings.accent.onDark.toARGB32();
      final PrayerSchedule? today = prayerTimes.today;
      final PrayerSchedule? tomorrow = prayerTimes.tomorrow;
      if (today != null && tomorrow != null) {
        await service.schedulePrayerTimes(
          schedules: <PrayerSchedule>[today, tomorrow],
          muezzin: settings.muezzin,
          enabled: settings.adhanEnabled,
          accentColor: accent,
          exact: exactAllowed,
        );
      }
      await service.scheduleSalawat(
        enabled: settings.salawatEnabled,
        intervalMinutes: settings.salawatMinutes,
        accentColor: accent,
      );
    } on Object catch (error) {
      debugPrint('notification sync failed: $error');
    } finally {
      _syncing = false;
    }
  }

  /// يضبط منطقة زمنية محلية حقيقية، وإلا استخدم انزياح الجهاز الحالي.
  Future<void> _setLocalTimeZone() async {
    try {
      final String name = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(name));
    } on Object {
      final int offsetMs = DateTime.now().timeZoneOffset.inMilliseconds;
      tz.setLocalLocation(
        tz.Location(
          'local',
          <int>[0],
          <int>[0],
          <tz.TimeZone>[
            tz.TimeZone(offsetMs, isDst: false, abbreviation: 'LOCAL'),
          ],
        ),
      );
    }
  }
}
