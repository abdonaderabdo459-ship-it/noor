import 'dart:math' as math;

/// إحداثيات الكعبة.
const double kKaabaLat = 21.4225;
const double kKaabaLng = 39.8262;

/// اتجاه القبلة من موقع: الزاوية من الشمال الحقيقي، في اتجاه عقارب الساعة.
double qiblaBearing({required double lat, required double lng}) {
  final double phi1 = _rad(lat);
  final double phi2 = _rad(kKaabaLat);
  final double deltaLng = _rad(kKaabaLng - lng);
  final double y = math.sin(deltaLng) * math.cos(phi2);
  final double x = math.cos(phi1) * math.sin(phi2) -
      math.sin(phi1) * math.cos(phi2) * math.cos(deltaLng);
  final double bearing = _deg(math.atan2(y, x));
  return (bearing + 360) % 360;
}

/// المسافة إلى الكعبة بالكيلومترات.
double qiblaDistanceKm({required double lat, required double lng}) {
  const double earthRadiusKm = 6371.0;
  final double phi1 = _rad(lat);
  final double phi2 = _rad(kKaabaLat);
  final double dPhi = _rad(kKaabaLat - lat);
  final double dLambda = _rad(kKaabaLng - lng);
  final double a = math.sin(dPhi / 2) * math.sin(dPhi / 2) +
      math.cos(phi1) * math.cos(phi2) * math.sin(dLambda / 2) * math.sin(dLambda / 2);
  return earthRadiusKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

/// اتجاه الجهاز من قراءتي المغناطيسية والتسارع (بوصلة مائلة).
///
/// يعيد الزاوية من الشمال المغناطيسي، أو null إذا كانت القراءة غير صالحة.
double? headingFromSensors({
  required double ax,
  required double ay,
  required double az,
  required double mx,
  required double my,
  required double mz,
}) {
  final double accNorm = math.sqrt(ax * ax + ay * ay + az * az);
  final double magNorm = math.sqrt(mx * mx + my * my + mz * mz);
  if (accNorm == 0 || magNorm == 0) {
    return null;
  }
  // الشرق = التسارع × المغناطيسية، والشمال = الشرق × التسارع.
  final double ex = ay * mz - az * my;
  final double ey = az * mx - ax * mz;
  final double ez = ax * my - ay * mx;
  final double nx = ay * ez - az * ey;
  final double heading = _deg(math.atan2(ex, nx));
  return (heading + 360) % 360;
}

/// فرق الزوايا بأقصر طريق، من -١٨٠ إلى ١٨٠.
double angleDelta(double a, double b) {
  double diff = (a - b) % 360;
  if (diff > 180) {
    diff -= 360;
  }
  if (diff < -180) {
    diff += 360;
  }
  return diff;
}

double _rad(double deg) => deg * math.pi / 180.0;
double _deg(double rad) => rad * 180.0 / math.pi;
