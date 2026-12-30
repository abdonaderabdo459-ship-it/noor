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
/// - أندرويد لا يعرف «كل نصف ساعة»؛ نجدول مجموعة إشعارات قادمة ثم نعيد الجدولة
///   عند فتح التطبيق.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;

  bool _ready = false;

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
    final AndroidFlutterLocalNotificationsPlugin? android =
    _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (android == null) {
      return false;
    }
    try {
      final bool granted =
          await android.requestNotificationsPermission() ?? false;
      return granted;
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
    final AndroidFlutterLocalNotificationsPlugin? android =
    _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    return await android?.canScheduleExactNotifications() ?? false;
  }

  Future<void> requestExactAlarmsPermission() async {
    if (!_ready) {
      return;
    }
    await _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestExactAlarmsPermission();
  }

  Future<void> _ensureChannel({
    required String id,
    required String name,
    required String sound,
    required int accentColor,
  }) async {
    final AndroidFlutterLocalNotificationsPlugin? android =
    _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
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
  }) =>
      AndroidNotificationDetails(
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
    if (!_ready || !enabled) {
      return;
    }
    final String channelId = 'adhan_${muezzin.id}';
    await _ensureChannel(
      id: channelId,
      name: 'الأذان · ${muezzin.label}',
      sound: muezzin.id,
      accentColor: accentColor,
    );

    int id = 1000;
    for (final PrayerSchedule schedule in schedules) {
      for (final PrayerEntry entry in schedule.entries) {
        if (entry.prayer == Prayer.sunrise) {
          continue;
        }
        final tz.TZDateTime when = tz.TZDateTime.from(entry.time, tz.local);
        if (when.isBefore(tz.TZDateTime.now(tz.local))) {
          continue;
        }
        await _plugin.zonedSchedule(
          id++,
          'حان وقت ${entry.prayer.arabicLabel}',
          'الله أكبر · ${schedule.hijriLabel}',
          when,
          NotificationDetails(
            android: _details(
              channelId: channelId,
              channelName: 'الأذان · ${muezzin.label}',
              sound: muezzin.id,
              accentColor: accentColor,
              bigText: 'حان وقت ${entry.prayer.arabicLabel} في '
                  '${_clockText(entry.time)}. تقبّل الله.',
            ),
          ),
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
          payload: 'prayer:${entry.prayer.name}',
        );
      }
    }
  }

  /// الصلاة على النبي كل مدة محددة. نجدول يومًا كاملًا ثم نعيد الجدولة عند الفتح.
  Future<void> scheduleSalawat({
    required bool enabled,
    required int intervalMinutes,
    required int accentColor,
  }) async {
    if (!_ready || !enabled || intervalMinutes <= 0) {
      return;
    }
    await _ensureChannel(
      id: 'salawat',
      name: 'الصلاة على النبي',
      sound: 'salawat_chime',
      accentColor: accentColor,
    );

    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    final int count = (24 * 60 / intervalMinutes).floor();
    for (int i = 1; i <= count; i++) {
      final tz.TZDateTime when = now.add(Duration(minutes: intervalMinutes * i));
      await _plugin.zonedSchedule(
        5000 + i,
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
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: 'salawat',
      );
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
