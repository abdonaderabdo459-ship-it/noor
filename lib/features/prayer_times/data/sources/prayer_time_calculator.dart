import 'dart:math' as math;

/// مواقيت يوم واحد بالساعة والدقيقة، محسوبة على الجهاز.
class ComputedTimes {
  const ComputedTimes({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
  });

  final DateTime fajr;
  final DateTime sunrise;
  final DateTime dhuhr;
  final DateTime asr;
  final DateTime maghrib;
  final DateTime isha;
}

/// حساب المواقيت فلكيًا (طريقة PrayTimes) بلا شبكة.
///
/// الزوايا وطريقة العصر تأتي من الطريقة المختارة، والتوقيت من إحداثيات المدينة.
class PrayerTimeCalculator {
  const PrayerTimeCalculator();

  ComputedTimes compute({
    required DateTime date,
    required double lat,
    required double lng,
    required double tzOffsetHours,
    required double fajrAngle,
    double? ishaAngle,
    int? ishaMinutes,
    int asrFactor = 1,
    double dhuhrMinutes = 0,
  }) {
    final double jDate = _julian(date.year, date.month, date.day) -
        lng / (15.0 * 24.0);

    double midDay(double time) {
      final double eqt = _sunPosition(jDate + time).equation;
      return _fixHour(12.0 - eqt);
    }

    double sunAngleTime(double angle, double time, {bool beforeNoon = true}) {
      final double decl = _sunPosition(jDate + time).declination;
      final double noon = midDay(time);
      final double cosValue =
          (-math.sin(_degToRad(angle)) - math.sin(_degToRad(decl)) * math.sin(_degToRad(lat))) /
              (math.cos(_degToRad(decl)) * math.cos(_degToRad(lat)));
      final double t = _radToDeg(math.acos(cosValue.clamp(-1.0, 1.0))) / 15.0;
      return noon + (beforeNoon ? -t : t);
    }

    double asrTime(double time) {
      final double decl = _sunPosition(jDate + time).declination;
      final double angle =
          -_radToDeg(math.atan(1.0 / (asrFactor + math.tan(_degToRad((lat - decl).abs())))));
      return sunAngleTime(angle, time, beforeNoon: false);
    }

    final double fajr = sunAngleTime(fajrAngle, 5.0 / 24.0);
    final double sunrise = sunAngleTime(0.833, 6.0 / 24.0);
    final double dhuhr = midDay(0.5) + dhuhrMinutes / 60.0;
    final double asr = asrTime(13.0 / 24.0);
    final double sunset = sunAngleTime(0.833, 18.0 / 24.0, beforeNoon: false);
    final double maghrib = sunset;
    final double isha = ishaAngle != null
        ? sunAngleTime(ishaAngle, 18.0 / 24.0, beforeNoon: false)
        : sunset + (ishaMinutes ?? 90) / 60.0;

    DateTime toDate(double hours) {
      final double local = _fixHour(hours + tzOffsetHours - lng / 15.0);
      final int totalMinutes = (local * 60.0).round();
      return DateTime(
        date.year,
        date.month,
        date.day,
        (totalMinutes ~/ 60) % 24,
        totalMinutes % 60,
      );
    }

    return ComputedTimes(
      fajr: toDate(fajr),
      sunrise: toDate(sunrise),
      dhuhr: toDate(dhuhr),
      asr: toDate(asr),
      maghrib: toDate(maghrib),
      isha: toDate(isha),
    );
  }

  static double _julian(int year, int month, int day) {
    if (month <= 2) {
      year -= 1;
      month += 12;
    }
    final int a = (year / 100).floor();
    final int b = 2 - a + (a / 4).floor();
    return (365.25 * (year + 4716)).floor() +
        (30.6001 * (month + 1)).floor() +
        day +
        b -
        1524.5;
  }

  static _SunPosition _sunPosition(double jd) {
    final double d = jd - 2451545.0;
    final double g = _fixAngle(357.529 + 0.98560028 * d);
    final double q = _fixAngle(280.459 + 0.98564736 * d);
    final double l =
        _fixAngle(q + 1.915 * math.sin(_degToRad(g)) + 0.020 * math.sin(_degToRad(2 * g)));
    final double e = 23.439 - 0.00000036 * d;
    final double ra =
        _radToDeg(math.atan2(math.cos(_degToRad(e)) * math.sin(_degToRad(l)), math.cos(_degToRad(l)))) /
            15.0;
    final double declination = _radToDeg(math.asin(math.sin(_degToRad(e)) * math.sin(_degToRad(l))));
    return _SunPosition(declination: declination, equation: q / 15.0 - _fixHour(ra));
  }

  static double _fixAngle(double angle) => _fix(angle, 360.0);
  static double _fixHour(double hour) => _fix(hour, 24.0);
  static double _fix(double value, double range) {
    final double result = value % range;
    return result < 0 ? result + range : result;
  }

  static double _degToRad(double deg) => deg * math.pi / 180.0;
  static double _radToDeg(double rad) => rad * 180.0 / math.pi;
}

class _SunPosition {
  const _SunPosition({required this.declination, required this.equation});

  final double declination;
  final double equation;
}
