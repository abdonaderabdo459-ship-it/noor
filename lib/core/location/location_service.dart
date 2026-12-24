import 'package:geolocator/geolocator.dart';
import 'package:noor/core/constants/prayer_coordinates.dart';

/// نتيجة محاولة قراءة الموقع.
class LocationResult {
  const LocationResult({this.coordinates, this.message});

  final PrayerCoordinates? coordinates;

  /// سبب الفشل بعبارة تُعرض للمستخدم، أو null عند النجاح.
  final String? message;

  bool get isSuccess => coordinates != null;
}

/// قراءة موقع الجهاز مع طلب الإذن في سياقه.
class LocationService {
  const LocationService();

  Future<LocationResult> current() async {
    final bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return const LocationResult(
        message: 'خدمة الموقع مغلقة في الهاتف. افتحها من إعدادات أندرويد ثم أعد المحاولة.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return const LocationResult(
        message: 'لم يُسمح بالوصول للموقع. يمكنك اختيار مدينتك يدويًا، والمواقيت تعمل كما هي.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      return const LocationResult(
        message: 'الوصول للموقع ممنوع من إعدادات التطبيق. يمكنك اختيار مدينتك يدويًا.',
      );
    }

    try {
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 12),
        ),
      );
      return LocationResult(
        coordinates: PrayerCoordinates(
          latitude: position.latitude,
          longitude: position.longitude,
        ),
      );
    } on Exception {
      return const LocationResult(
        message: 'تعذّر قراءة الموقع الآن. جرّب في مكان مكشوف، أو اختر مدينتك يدويًا.',
      );
    }
  }
}
