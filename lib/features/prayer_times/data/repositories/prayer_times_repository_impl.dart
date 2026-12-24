import 'package:flutter/foundation.dart';
import 'package:noor/core/constants/prayer_coordinates.dart';
import 'package:noor/core/constants/prayer_geo.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/core/utils/arabic_formatters.dart';
import 'package:noor/core/utils/hijri_date.dart';
import 'package:noor/features/prayer_times/data/datasources/prayer_times_remote_data_source.dart';
import 'package:noor/features/prayer_times/data/sources/prayer_time_calculator.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:noor/features/prayer_times/domain/repositories/prayer_times_repository.dart';

/// المواقيت من الخدمة أولًا، وإن تعذّرت تُحسب على الجهاز من إحداثيات المدينة.
class PrayerTimesRepositoryImpl implements PrayerTimesRepository {
  const PrayerTimesRepositoryImpl({
    required PrayerTimesRemoteDataSource remoteDataSource,
    PrayerTimeCalculator calculator = const PrayerTimeCalculator(),
  })  : _remoteDataSource = remoteDataSource,
        _calculator = calculator;

  final PrayerTimesRemoteDataSource _remoteDataSource;
  final PrayerTimeCalculator _calculator;

  @override
  Future<PrayerSchedule> scheduleFor({
    required DateTime date,
    required PrayerLocation location,
    required CalculationMethod method,
    int school = 0,
    PrayerCoordinates? coordinates,
  }) async {
    try {
      return await _remoteDataSource.fetch(
        date: date,
        location: location,
        method: method,
        school: school,
        coordinates: coordinates,
      );
    } on Exception catch (error) {
      debugPrint('تعذّر جلب المواقيت من الخدمة، نحسبها على الجهاز: $error');
      return _computeOnDevice(
        date: date,
        location: location,
        method: method,
        school: school,
        coordinates: coordinates,
      );
    }
  }

  PrayerSchedule _computeOnDevice({
    required DateTime date,
    required PrayerLocation location,
    required CalculationMethod method,
    required int school,
    PrayerCoordinates? coordinates,
  }) {
    final PrayerGeo? cityGeo = kPrayerGeo[location.id];
    final PrayerGeo? geo = coordinates == null
        ? cityGeo
        : PrayerGeo(
            lat: coordinates.latitude,
            lng: coordinates.longitude,
            standardOffset: cityGeo?.standardOffset ?? 2,
            dst: cityGeo?.dst ?? DstRule.none,
            declination: cityGeo?.declination ?? 0,
          );
    if (geo == null) {
      throw StateError('لا إحداثيات محفوظة لهذه المدينة.');
    }

    final _MethodParams params = _paramsFor(method.id);
    final ComputedTimes times = _calculator.compute(
      date: DateTime(date.year, date.month, date.day),
      lat: geo.lat,
      lng: geo.lng,
      tzOffsetHours: offsetForDate(geo, date),
      fajrAngle: params.fajrAngle,
      ishaAngle: params.ishaAngle,
      ishaMinutes: params.ishaMinutes,
      asrFactor: school == 1 ? 2 : 1,
    );

    final HijriDate hijri = HijriDate.fromGregorian(date);

    return PrayerSchedule(
      source: PrayerSource.device,
      date: DateTime(date.year, date.month, date.day),
      hijriLabel:
          '${ArabicFormatters.number(hijri.day)} ${hijri.monthName} ${ArabicFormatters.number(hijri.year)} هـ',
      times: <Prayer, DateTime>{
        Prayer.fajr: times.fajr,
        Prayer.sunrise: times.sunrise,
        Prayer.dhuhr: times.dhuhr,
        Prayer.asr: times.asr,
        Prayer.maghrib: times.maghrib,
        Prayer.isha: times.isha,
      },
    );
  }
}

/// زوايا الطريقة كما تعرّفها خدمة Aladhan، حتى تبقى الأرقام هي نفسها.
class _MethodParams {
  const _MethodParams({required this.fajrAngle, this.ishaAngle, this.ishaMinutes});

  final double fajrAngle;
  final double? ishaAngle;
  final int? ishaMinutes;
}

_MethodParams _paramsFor(int methodId) {
  switch (methodId) {
    case 1:
      return const _MethodParams(fajrAngle: 18, ishaAngle: 18);
    case 2:
      return const _MethodParams(fajrAngle: 15, ishaAngle: 15);
    case 3:
      return const _MethodParams(fajrAngle: 18, ishaAngle: 17);
    case 4:
      return const _MethodParams(fajrAngle: 18.5, ishaMinutes: 90);
    case 5:
      return const _MethodParams(fajrAngle: 19.5, ishaAngle: 17.5);
    case 8:
      return const _MethodParams(fajrAngle: 19.5, ishaMinutes: 90);
    case 9:
      return const _MethodParams(fajrAngle: 18, ishaAngle: 17.5);
    case 10:
      return const _MethodParams(fajrAngle: 18, ishaMinutes: 90);
    case 13:
      return const _MethodParams(fajrAngle: 18, ishaAngle: 17);
    case 16:
      return const _MethodParams(fajrAngle: 18.2, ishaAngle: 18.2);
    case 17:
      return const _MethodParams(fajrAngle: 20, ishaAngle: 18);
    case 21:
      return const _MethodParams(fajrAngle: 19, ishaAngle: 17);
    default:
      return const _MethodParams(fajrAngle: 19.5, ishaAngle: 17.5);
  }
}
