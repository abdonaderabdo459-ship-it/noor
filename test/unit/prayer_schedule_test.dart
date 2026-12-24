import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';

PrayerSchedule _schedule() {
  final DateTime day = DateTime(2026, 12, 15);
  return PrayerSchedule(
    date: day,
    hijriLabel: '6 رجب 1448 هـ',
    times: <Prayer, DateTime>{
      Prayer.fajr: DateTime(2026, 12, 15, 5, 11),
      Prayer.sunrise: DateTime(2026, 12, 15, 6, 43),
      Prayer.dhuhr: DateTime(2026, 12, 15, 11, 50),
      Prayer.asr: DateTime(2026, 12, 15, 14, 39),
      Prayer.maghrib: DateTime(2026, 12, 15, 16, 57),
      Prayer.isha: DateTime(2026, 12, 15, 18, 20),
    },
  );
}

void main() {
  group('PrayerSchedule', () {
    test('يرتب الصلوات حسب ترتيب اليوم', () {
      expect(
        _schedule().entries.map((PrayerEntry entry) => entry.prayer).toList(),
        Prayer.values,
      );
    });

    test('يعيد الصلاة القادمة بعد لحظة معينة', () {
      final PrayerEntry? next =
          _schedule().nextEntry(DateTime(2026, 12, 15, 12, 0));
      expect(next?.prayer, Prayer.asr);
    });

    test('لا يعيد شيئًا بعد العشاء', () {
      expect(
        _schedule().nextEntry(DateTime(2026, 12, 15, 23, 0)),
        isNull,
      );
    });
  });
}
