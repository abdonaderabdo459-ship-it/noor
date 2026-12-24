import 'package:noor/core/constants/api_endpoints.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/core/network/api_client.dart';
import 'package:noor/features/prayer_times/data/models/prayer_schedule_model.dart';
import 'package:noor/core/constants/prayer_coordinates.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';

/// قراءة المواقيت من خدمة Aladhan.
class PrayerTimesRemoteDataSource {
  const PrayerTimesRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<PrayerSchedule> fetch({
    required DateTime date,
    required PrayerLocation location,
    required CalculationMethod method,
    int school = 0,
    PrayerCoordinates? coordinates,
  }) async {
    final dynamic response = await _apiClient.getJson(
      coordinates == null
          ? ApiEndpoints.prayerTimings(
              date: date,
              city: location.city,
              country: location.country,
              methodId: method.id,
              school: school,
            )
          : ApiEndpoints.prayerTimingsByCoords(
              date: date,
              latitude: coordinates.latitude,
              longitude: coordinates.longitude,
              methodId: method.id,
              school: school,
            ),
    );

    final Map<String, dynamic>? data =
        (response as Map<String, dynamic>?)?['data'] as Map<String, dynamic>?;
    if (data == null) {
      throw const ApiException('الخدمة ما رجّعتش مواقيت لهذا اليوم.');
    }

    return PrayerScheduleModel.fromAladhan(data, date);
  }
}
