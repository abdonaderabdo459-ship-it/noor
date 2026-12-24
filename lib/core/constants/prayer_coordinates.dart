/// إحداثيات موقع الجهاز حين يختار المستخدم «استخدم موقعي».
class PrayerCoordinates {
  const PrayerCoordinates({
    required this.latitude,
    required this.longitude,
    this.label,
  });

  final double latitude;
  final double longitude;

  /// اسم تقريبي للعرض، مثل «موقعي الحالي».
  final String? label;

  /// أقرب مدينة من القائمة المحفوظة، لاسم العرض وللميل المغناطيسي.
  String? nearestCityId(List<String> ids, Map<String, (double, double)> positions) {
    String? best;
    double bestDistance = double.infinity;
    for (final String id in ids) {
      final (double, double)? position = positions[id];
      if (position == null) {
        continue;
      }
      final double dLat = position.$1 - latitude;
      final double dLng = position.$2 - longitude;
      final double distance = dLat * dLat + dLng * dLng;
      if (distance < bestDistance) {
        bestDistance = distance;
        best = id;
      }
    }
    return best;
  }
}
