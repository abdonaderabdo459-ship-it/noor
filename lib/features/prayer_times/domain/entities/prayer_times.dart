import 'package:flutter/material.dart';

/// الصلوات الخمس مع الشروق (يُعرض للعلم فقط).
enum Prayer { fajr, sunrise, dhuhr, asr, maghrib, isha }

extension PrayerInfo on Prayer {
  String get arabicLabel => switch (this) {
    Prayer.fajr => 'الفجر',
    Prayer.sunrise => 'الشروق',
    Prayer.dhuhr => 'الظهر',
    Prayer.asr => 'العصر',
    Prayer.maghrib => 'المغرب',
    Prayer.isha => 'العشاء',
  };

  IconData get icon => switch (this) {
    Prayer.fajr => Icons.nights_stay_rounded,
    Prayer.sunrise => Icons.wb_twilight_rounded,
    Prayer.dhuhr => Icons.wb_sunny_rounded,
    Prayer.asr => Icons.sunny_snowing,
    Prayer.maghrib => Icons.wb_twilight_rounded,
    Prayer.isha => Icons.dark_mode_rounded,
  };

  bool get isPrayer => this != Prayer.sunrise;
}

/// موعد صلاة واحد.
class PrayerEntry {
  const PrayerEntry({required this.prayer, required this.time});

  final Prayer prayer;
  final DateTime time;
}

/// مصدر المواقيت: الخدمة عبر الإنترنت أو حساب على الجهاز.
enum PrayerSource { api, device }

/// مواقيت يوم كامل في مدينة معيّنة.
class PrayerSchedule {
  const PrayerSchedule({
    required this.date,
    required this.hijriLabel,
    required this.times,
    this.source = PrayerSource.api,
  });

  final DateTime date;
  final String hijriLabel;

  /// من أين جاءت المواقيت؛ يُعرض للمستخدم حين تكون محسوبة على الجهاز.
  final PrayerSource source;
  final Map<Prayer, DateTime> times;

  List<PrayerEntry> get entries => <PrayerEntry>[
    for (final Prayer prayer in Prayer.values)
      if (times[prayer] != null)
        PrayerEntry(prayer: prayer, time: times[prayer]!),
  ];

  /// أول موعد بعد اللحظة الحالية داخل هذا اليوم.
  PrayerEntry? nextEntry(DateTime now) {
    for (final PrayerEntry entry in entries) {
      if (entry.time.isAfter(now)) {
        return entry;
      }
    }
    return null;
  }
}
