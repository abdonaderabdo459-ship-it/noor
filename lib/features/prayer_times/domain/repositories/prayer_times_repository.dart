import 'package:noor/core/constants/prayer_coordinates.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';

/// عقد الوصول لمواقيت الصلاة.
abstract interface class PrayerTimesRepository {
  Future<PrayerSchedule> scheduleFor({
    required DateTime date,
    required PrayerLocation location,
    required CalculationMethod method,
    int school = 0,
    PrayerCoordinates? coordinates,
  });
}
