import 'dart:ui' show Color;

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:noor/core/notifications/muezzin.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// جدولة إشعارات الأذان والصلاة على النبي.
///
/// حدود أندرويد التي بُني عليها هذا الملف:
/// - الصوت يخصّ «قناة» الإشعار، ولا يمكن تغييره بعد إنشائها، لذا لكل مؤذن قناة.
/// - لون الإشعار يُلوّن الأيقونة الصغيرة واسم التطبيق فقط، لا الخلفية.
/// - الأيقونة الصغيرة يجب أن تكون بيضاء على شفاف.
/// - الصلاة على النبي تُجدول كمنبّهات تتكرر يوميًا، فلا تحتاج فتح التطبيق.
/// - مواقيت الصلاة تتغير كل يوم، فنجدولها لأيام قادمة ثم نجددها عند الفتح.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  bool _ready = false;

  /// أقصى عدد أيام للأذان. بعض الأجهزة لا تقبل أكثر من ٥٠٠ منبّه للتطبيق.
  static const int prayerDays = 30;

  static const int _renewId = 900;
  static const int _prayerBaseId = 1000;
  static const int _salawatBaseId = 5000;
  static const int _salawatEndId = 10000;

  /// يُنادى عند الضغط على إشعار (يحمل اسم الصلاة أو salawat).
  ValueChanged<String>? onPayload;

  Future<void> init() async {
    if (_ready) {
      return;
    }
    try {
      tzdata.initializeTimeZones();
      const AndroidInitializationSettings android =
      AndroidInitializationSettings('@drawable/ic_notification');
      await _plugin.initialize(
        const InitializationSettings(android: android),
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final String? payload = response.payload;
          if (payload != null && payload.isNotEmpty) {
            onPayload?.call(payload);
          }
        },
      );
      _ready = true;
    } on Object catch (error) {
      // في الاختبارات وأي منصة بلا تنفيذ أصلي: نتجاهل بهدوء.
      debugPrint('notifications unavailable: $error');
      _ready = false;
    }
  }

  Future<bool> requestPermissions() async {
    if (!_ready) {
      return false;
    }
    final AndroidFlutterLocalNotificationsPlugin? android = _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
    >();
    if (android == null) {
      return false;
    }
    try {
      return await android.requestNotificationsPermission() ?? false;
    } on Object catch (error) {
      debugPrint('permission request failed: $error');
      return false;
    }
  }

  /// هل يسمح النظام بالمنبّهات الدقيقة؟ (أندرويد ١٢+)
  Future<bool> canScheduleExactAlarms() async {
    if (!_ready) {
      return false;
    }
    final AndroidFlutterLocalNotificationsPlugin? android = _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
    >();
    return await android?.canScheduleExactNotifications() ?? false;
  }

  Future<void> requestExactAlarmsPermission() async {
    if (!_ready) {
      return;
    }
    await _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
    >()
        ?.requestExactAlarmsPermission();
  }

  Future<void> _ensureChannel({
    required String id,
    required String name,
    required String sound,
    required int accentColor,
  }) async {
    final AndroidFlutterLocalNotificationsPlugin? android = _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
    >();
    if (android == null) {
      return;
    }
    await android.createNotificationChannel(
      AndroidNotificationChannel(
        id,
        name,
        description: 'صوت الأذان والصلاة على النبي',
        importance: Importance.max,
        playSound: true,
        sound: RawResourceAndroidNotificationSound(sound),
        audioAttributesUsage: AudioAttributesUsage.alarm,
        enableVibration: true,
      ),
    );
  }

  AndroidNotificationDetails _details({
    required String channelId,
    required String channelName,
    required String sound,
    required int accentColor,
    required String bigText,
  }) => AndroidNotificationDetails(
    channelId,
    channelName,
    channelDescription: 'صوت الأذان والصلاة على النبي',
    importance: Importance.max,
    priority: Priority.max,
    color: Color(accentColor),
    icon: '@drawable/ic_notification',
    playSound: true,
    sound: RawResourceAndroidNotificationSound(sound),
    audioAttributesUsage: AudioAttributesUsage.alarm,
    category: AndroidNotificationCategory.alarm,
    styleInformation: BigTextStyleInformation(bigText, contentTitle: null),
    visibility: NotificationVisibility.public,
    ticker: channelName,
  );

  /// يجدول إشعارًا لكل صلاة في المواقيت المعطاة، بصوت المؤذن المختار.
  Future<void> schedulePrayerTimes({
    required List<PrayerSchedule> schedules,
    required Muezzin muezzin,
    required bool enabled,
    required int accentColor,
    bool exact = true,
  }) async {
    if (!_ready) {
      return;
    }
    if (!enabled) {
      await _cancelRange(_renewId, _salawatBaseId);
      return;
    }

    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    final List<(PrayerSchedule, PrayerEntry)> upcoming =
    <(PrayerSchedule, PrayerEntry)>[
      for (final PrayerSchedule schedule in schedules)
        for (final PrayerEntry entry in schedule.entries)
          if (entry.prayer != Prayer.sunrise && entry.time.isAfter(now))
            (schedule, entry),
    ]..sort((a, b) => a.$2.time.compareTo(b.$2.time));

    // لو مفيش مواقيت جديدة (مثلًا بلا إنترنت) نسيب المجدول زي ما هو.
    if (upcoming.isEmpty) {
      return;
    }
    if (upcoming.length > prayerDays * 5) {
      upcoming.length = prayerDays * 5;
    }

    final String channelId = 'adhan_${muezzin.id}';
    await _ensureChannel(
      id: channelId,
      name: 'الأذان · ${muezzin.label}',
      sound: muezzin.id,
      accentColor: accentColor,
    );
    final AndroidScheduleMode mode = await _scheduleMode(exact);
    await _cancelRange(_renewId, _salawatBaseId);

    int id = _prayerBaseId;
    for (final (PrayerSchedule schedule, PrayerEntry entry) in upcoming) {
      await _plugin.zonedSchedule(
        id++,
        'حان وقت ${entry.prayer.arabicLabel}',
        'الله أكبر · ${schedule.hijriLabel}',
        tz.TZDateTime.from(entry.time, tz.local),
        NotificationDetails(
          android: _details(
            channelId: channelId,
            channelName: 'الأذان · ${muezzin.label}',
            sound: muezzin.id,
            accentColor: accentColor,
            bigText:
            'حان وقت ${entry.prayer.arabicLabel} في '
                '${_clockText(entry.time)}. تقبّل الله.',
          ),
        ),
        androidScheduleMode: mode,
        payload: 'prayer:${entry.prayer.name}',
      );
    }

    await _scheduleRenewReminder(upcoming, accentColor, mode);
  }

  /// قبل ما المواقيت المجدولة تخلص بيوم، نفكّر المستخدم يفتح التطبيق.
  Future<void> _scheduleRenewReminder(
      List<(PrayerSchedule, PrayerEntry)> upcoming,
      int accentColor,
      AndroidScheduleMode mode,
      ) async {
    if (upcoming.length <= 5) {
      return;
    }
    await _ensureChannel(
      id: 'salawat',
      name: 'الصلاة على النبي',
      sound: 'salawat_chime',
      accentColor: accentColor,
    );
    final DateTime time = upcoming[upcoming.length - 6].$2.time;
    await _plugin.zonedSchedule(
      _renewId,
      'جدّد مواعيد الأذان',
      'افتح التطبيق علشان إشعارات الأذان ما تقفش',
      tz.TZDateTime.from(time.add(const Duration(minutes: 10)), tz.local),
      NotificationDetails(
        android: _details(
          channelId: 'salawat',
          channelName: 'الصلاة على النبي',
          sound: 'salawat_chime',
          accentColor: accentColor,
          bigText: 'افتح التطبيق علشان إشعارات الأذان ما تقفش',
        ),
      ),
      androidScheduleMode: mode,
    );
  }

  /// الصلاة على النبي كل مدة محددة، بمنبّهات تتكرر كل يوم من غير فتح التطبيق.
  Future<void> scheduleSalawat({
    required bool enabled,
    required int intervalMinutes,
    required int accentColor,
  }) async {
    if (!_ready) {
      return;
    }
    await _cancelRange(_salawatBaseId, _salawatEndId);
    if (!enabled || intervalMinutes <= 0) {
      return;
    }
    await _ensureChannel(
      id: 'salawat',
      name: 'الصلاة على النبي',
      sound: 'salawat_chime',
      accentColor: accentColor,
    );
    final AndroidScheduleMode mode = await _scheduleMode(true);

    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    final tz.TZDateTime midnight = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
    );

    int id = _salawatBaseId;
    for (int minute = 0; minute < 24 * 60; minute += intervalMinutes) {
      tz.TZDateTime when = midnight.add(Duration(minutes: minute));
      if (!when.isAfter(now)) {
        when = when.add(const Duration(days: 1));
      }
      await _plugin.zonedSchedule(
        id++,
        'صلّي على النبي ﷺ',
        'اللهم صلِّ وسلِّم على نبينا محمد',
        when,
        NotificationDetails(
          android: _details(
            channelId: 'salawat',
            channelName: 'الصلاة على النبي',
            sound: 'salawat_chime',
            accentColor: accentColor,
            bigText: 'اللهم صلِّ وسلِّم على نبينا محمد ﷺ',
          ),
        ),
        androidScheduleMode: mode,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: 'salawat',
      );
    }
  }


  Future<AndroidScheduleMode> _scheduleMode(bool exact) async =>
      exact && await canScheduleExactAlarms()
          ? AndroidScheduleMode.exactAllowWhileIdle
          : AndroidScheduleMode.inexactAllowWhileIdle;

  Future<void> _cancelRange(int from, int to) async {
    final List<PendingNotificationRequest> pending = await _plugin
        .pendingNotificationRequests();
    for (final PendingNotificationRequest request in pending) {
      if (request.id >= from && request.id < to) {
        await _plugin.cancel(request.id);
      }
    }
  }

  Future<void> cancelAll() async {
    if (!_ready) {
      return;
    }
    await _plugin.cancelAll();
  }

  String _clockText(DateTime time) {
    final int hour12 = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final String minute = time.minute.toString().padLeft(2, '0');
    return '$hour12:$minute';
  }
}
