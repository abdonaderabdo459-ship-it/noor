import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_geo.dart';
import 'package:noor/features/prayer_times/data/sources/prayer_time_calculator.dart';

/// يحرس اتفاق الحساب المحلي مع أرقام الخدمة (القاهرة، طريقة الهيئة المصرية 19.5/17.5).
void main() {
  test('الحساب المحلي يطابق أرقام الخدمة بدقيقة واحدة على الأكثر', () {
    final PrayerGeo geo = kPrayerGeo['cairo']!;
    const PrayerTimeCalculator calculator = PrayerTimeCalculator();

    // أرقام خدمة Aladhan للقاهرة، ديسمبر ٢٠٢٦، بالدقائق من منتصف الليل.
    const Map<int, List<int>> service = <int, List<int>>{
      15: <int>[311, 403, 710, 878, 1017, 1100],
      16: <int>[311, 404, 711, 879, 1017, 1100],
      17: <int>[312, 404, 711, 879, 1018, 1101],
      18: <int>[312, 405, 712, 880, 1018, 1101],
      19: <int>[313, 406, 712, 880, 1019, 1102],
      20: <int>[313, 406, 713, 880, 1019, 1102],
      21: <int>[314, 407, 713, 881, 1019, 1103],
    };

    int worst = 0;
    for (final MapEntry<int, List<int>> day in service.entries) {
      final DateTime date = DateTime(2026, 12, day.key);
      final ComputedTimes times = calculator.compute(
        date: date,
        lat: geo.lat,
        lng: geo.lng,
        tzOffsetHours: offsetForDate(geo, date),
        fajrAngle: 19.5,
        ishaAngle: 17.5,
      );
      final List<DateTime> local = <DateTime>[
        times.fajr,
        times.sunrise,
        times.dhuhr,
        times.asr,
        times.maghrib,
        times.isha,
      ];
      for (int i = 0; i < local.length; i++) {
        final int minutes = local[i].hour * 60 + local[i].minute;
        final int diff = (minutes - day.value[i]).abs();
        if (diff > worst) {
          worst = diff;
        }
      }
    }

    expect(worst, lessThanOrEqualTo(1));
  });
}
