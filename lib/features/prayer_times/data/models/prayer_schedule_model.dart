import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';

/// تحويل رد خدمة Aladhan إلى كائن [PrayerSchedule].
abstract final class PrayerScheduleModel {
  static PrayerSchedule fromAladhan(Map<String, dynamic> data, DateTime date) {
    final Map<String, dynamic> timings =
        (data['timings'] as Map<String, dynamic>?) ?? <String, dynamic>{};
    final Map<String, dynamic> dateBlock =
        (data['date'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final Map<Prayer, DateTime?> parsed = <Prayer, DateTime?>{
      Prayer.fajr: _parse(timings['Fajr'], date),
      Prayer.sunrise: _parse(timings['Sunrise'], date),
      Prayer.dhuhr: _parse(timings['Dhuhr'], date),
      Prayer.asr: _parse(timings['Asr'], date),
      Prayer.maghrib: _parse(timings['Maghrib'], date),
      Prayer.isha: _parse(timings['Isha'], date),
    };

    return PrayerSchedule(
      date: DateTime(date.year, date.month, date.day),
      hijriLabel: _hijriLabel(dateBlock['hijri'] as Map<String, dynamic>?),
      times: <Prayer, DateTime>{
        for (final MapEntry<Prayer, DateTime?> entry in parsed.entries)
          if (entry.value != null) entry.key: entry.value!,
      },
    );
  }

  /// الخدمة ترجع الوقت كـ "05:11" وأحيانًا "05:11 (EET)".
  static DateTime? _parse(Object? raw, DateTime date) {
    if (raw is! String) {
      return null;
    }
    final List<String> parts = raw.trim().split(' ').first.split(':');
    if (parts.length < 2) {
      return null;
    }
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) {
      return null;
    }
    return DateTime(date.year, date.month, date.day, hour, minute);
  }

  static String _hijriLabel(Map<String, dynamic>? hijri) {
    if (hijri == null) {
      return '';
    }
    final String day = (hijri['day'] ?? '').toString();
    final String year = (hijri['year'] ?? '').toString();
    final Map<String, dynamic>? month = hijri['month'] as Map<String, dynamic>?;
    final String monthName = (month?['ar'] ?? '').toString();
    return '${ArabicFormatters.number(day)} $monthName ${ArabicFormatters.number(year)} هـ';
  }
}
