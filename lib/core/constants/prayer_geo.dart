/// إحداثيات المدينة ومنطقتها الزمنية، لحساب المواقيت على الجهاز بلا شبكة.
enum DstRule { none, egypt, lebanon }

class PrayerGeo {
  const PrayerGeo({
    required this.lat,
    required this.lng,
    required this.standardOffset,
    this.dst = DstRule.none,
    this.declination = 0,
  });

  final double lat;
  final double lng;

  /// فرق التوقيت القياسي عن UTC بالساعات.
  final double standardOffset;
  final DstRule dst;
  final double declination;
}

const Map<String, PrayerGeo> kPrayerGeo = <String, PrayerGeo>{
  'cairo': PrayerGeo(lat: 30.0444, lng: 31.2357, standardOffset: 2, dst: DstRule.egypt, declination: 4.2),
  'giza': PrayerGeo(lat: 30.0131, lng: 31.2089, standardOffset: 2, dst: DstRule.egypt, declination: 4.2),
  'alexandria': PrayerGeo(lat: 31.2001, lng: 29.9187, standardOffset: 2, dst: DstRule.egypt, declination: 4.2),
  'mansoura': PrayerGeo(lat: 31.0409, lng: 31.3785, standardOffset: 2, dst: DstRule.egypt, declination: 4.2),
  'tanta': PrayerGeo(lat: 30.7885, lng: 31.0019, standardOffset: 2, dst: DstRule.egypt, declination: 4.2),
  'zagazig': PrayerGeo(lat: 30.5877, lng: 31.5020, standardOffset: 2, dst: DstRule.egypt, declination: 4.2),
  'ismailia': PrayerGeo(lat: 30.5965, lng: 32.2715, standardOffset: 2, dst: DstRule.egypt, declination: 4.1),
  'portsaid': PrayerGeo(lat: 31.2653, lng: 32.3019, standardOffset: 2, dst: DstRule.egypt, declination: 4.1),
  'suez': PrayerGeo(lat: 29.9668, lng: 32.5498, standardOffset: 2, dst: DstRule.egypt, declination: 4.1),
  'damietta': PrayerGeo(lat: 31.4165, lng: 31.8133, standardOffset: 2, dst: DstRule.egypt, declination: 4.2),
  'fayoum': PrayerGeo(lat: 29.3084, lng: 30.8428, standardOffset: 2, dst: DstRule.egypt, declination: 4.2),
  'minya': PrayerGeo(lat: 28.1099, lng: 30.7503, standardOffset: 2, dst: DstRule.egypt, declination: 4.2),
  'asyut': PrayerGeo(lat: 27.1809, lng: 31.1837, standardOffset: 2, dst: DstRule.egypt, declination: 4.1),
  'sohag': PrayerGeo(lat: 26.5591, lng: 31.6957, standardOffset: 2, dst: DstRule.egypt, declination: 4.1),
  'qena': PrayerGeo(lat: 26.1551, lng: 32.7160, standardOffset: 2, dst: DstRule.egypt, declination: 4.1),
  'luxor': PrayerGeo(lat: 25.6872, lng: 32.6396, standardOffset: 2, dst: DstRule.egypt, declination: 4.0),
  'aswan': PrayerGeo(lat: 24.0889, lng: 32.8998, standardOffset: 2, dst: DstRule.egypt, declination: 3.9),
  'hurghada': PrayerGeo(lat: 27.2579, lng: 33.8116, standardOffset: 2, dst: DstRule.egypt, declination: 4.0),
  'sharm': PrayerGeo(lat: 27.9158, lng: 34.3300, standardOffset: 2, dst: DstRule.egypt, declination: 3.9),
  'makkah': PrayerGeo(lat: 21.3891, lng: 39.8579, standardOffset: 3, declination: 3.0),
  'madinah': PrayerGeo(lat: 24.5247, lng: 39.5692, standardOffset: 3, declination: 3.4),
  'riyadh': PrayerGeo(lat: 24.7136, lng: 46.6753, standardOffset: 3, declination: 2.6),
  'jeddah': PrayerGeo(lat: 21.4858, lng: 39.1925, standardOffset: 3, declination: 3.0),
  'dubai': PrayerGeo(lat: 25.2048, lng: 55.2708, standardOffset: 4, declination: 2.0),
  'abudhabi': PrayerGeo(lat: 24.4539, lng: 54.3773, standardOffset: 4, declination: 2.0),
  'doha': PrayerGeo(lat: 25.2854, lng: 51.5310, standardOffset: 3, declination: 2.2),
  'kuwait': PrayerGeo(lat: 29.3759, lng: 47.9774, standardOffset: 3, declination: 2.6),
  'amman': PrayerGeo(lat: 31.9454, lng: 35.9284, standardOffset: 3, declination: 4.0),
  'beirut': PrayerGeo(lat: 33.8938, lng: 35.5018, standardOffset: 2, dst: DstRule.lebanon, declination: 4.4),
  'damascus': PrayerGeo(lat: 33.5138, lng: 36.2765, standardOffset: 3, declination: 4.4),
  'baghdad': PrayerGeo(lat: 33.3152, lng: 44.3661, standardOffset: 3, declination: 3.4),
  'khartoum': PrayerGeo(lat: 15.5007, lng: 32.5599, standardOffset: 2, declination: 3.0),
  'tripoli': PrayerGeo(lat: 32.8872, lng: 13.1913, standardOffset: 2, declination: 2.4),
  'tunis': PrayerGeo(lat: 36.8065, lng: 10.1815, standardOffset: 1, declination: 1.4),
  'algiers': PrayerGeo(lat: 36.7538, lng: 3.0588, standardOffset: 1, declination: 0.6),
  'rabat': PrayerGeo(lat: 34.0209, lng: -6.8416, standardOffset: 1, declination: -1.0),
  'casablanca': PrayerGeo(lat: 33.5731, lng: -7.5898, standardOffset: 1, declination: -1.5),
  'istanbul': PrayerGeo(lat: 41.0082, lng: 28.9784, standardOffset: 3, declination: 5.0),
};

/// فرق التوقيت الفعلي عن UTC في تاريخ معيّن، مع التوقيت الصيفي حيث ينطبق.
double offsetForDate(PrayerGeo geo, DateTime date) {
  switch (geo.dst) {
    case DstRule.none:
      return geo.standardOffset;
    case DstRule.egypt:
      // من الجمعة الأخيرة في أبريل إلى الخميس الأخير في أكتوبر.
      final DateTime start = _lastWeekday(date.year, 4, DateTime.friday);
      final DateTime end = _lastWeekday(date.year, 10, DateTime.thursday);
      final DateTime day = DateTime.utc(date.year, date.month, date.day);
      final bool inDst = !day.isBefore(start) && day.isBefore(end);
      return geo.standardOffset + (inDst ? 1 : 0);
    case DstRule.lebanon:
      final DateTime start = _lastWeekday(date.year, 3, DateTime.sunday);
      final DateTime end = _lastWeekday(date.year, 10, DateTime.sunday);
      final DateTime day = DateTime.utc(date.year, date.month, date.day);
      final bool inDst = !day.isBefore(start) && day.isBefore(end);
      return geo.standardOffset + (inDst ? 1 : 0);
  }
}

DateTime _lastWeekday(int year, int month, int weekday) {
  final DateTime lastDay = DateTime.utc(year, month + 1, 0);
  int diff = lastDay.weekday - weekday;
  if (diff < 0) {
    diff += 7;
  }
  return DateTime.utc(year, month, lastDay.day - diff);
}
