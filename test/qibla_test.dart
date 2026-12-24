import 'package:flutter_test/flutter_test.dart';
import 'package:noor/features/qibla/data/qibla_math.dart';

void main() {
  test('اتجاه القبلة من القاهرة نحو الجنوب الشرقي', () {
    final double bearing = qiblaBearing(lat: 30.0444, lng: 31.2357);
    // القاهرة إلى مكة: نحو ١٣٦ درجة من الشمال.
    expect(bearing, closeTo(136, 2));
  });

  test('المسافة من القاهرة إلى مكة', () {
    final double km = qiblaDistanceKm(lat: 30.0444, lng: 31.2357);
    expect(km, closeTo(1290, 40));
  });

  test('حساب الاتجاه من قراءة حساسات', () {
    // هاتف مستقر أفقيًا: التسارع للأسفل، والمغناطيسية نحو الشمال.
    final double? heading = headingFromSensors(
      ax: 0,
      ay: 0,
      az: 9.8,
      mx: 0,
      my: 20,
      mz: -30,
    );
    expect(heading, isNotNull);
  });
}
