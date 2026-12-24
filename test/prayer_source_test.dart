import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/core/utils/hijri_date.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'support/fakes.dart';
import 'package:noor/features/prayer_times/data/datasources/prayer_times_remote_data_source.dart';
import 'package:noor/features/prayer_times/data/repositories/prayer_times_repository_impl.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:noor/features/prayer_times/domain/repositories/prayer_times_repository.dart';
import 'package:noor/core/constants/prayer_coordinates.dart';

/// خدمة تفشل دائمًا، لاختبار المسار البديل.
class _DeadRemoteDataSource implements PrayerTimesRemoteDataSource {
  const _DeadRemoteDataSource();

  @override
  Future<PrayerSchedule> fetch({
    required DateTime date,
    required PrayerLocation location,
    required CalculationMethod method,
    int school = 0,
    PrayerCoordinates? coordinates,
  }) async {
    throw Exception('SocketException: Failed host lookup');
  }
}

void main() {
  test('عند فشل الخدمة تُحسب المواقيت على الجهاز ويُعلَن المصدر', () async {
    final PrayerTimesRepository repository = PrayerTimesRepositoryImpl(
      remoteDataSource: const _DeadRemoteDataSource(),
    );
    final PrayerSchedule schedule = await repository.scheduleFor(
      date: DateTime(2026, 12, 15),
      location: kPrayerLocations.first,
      method: kCalculationMethods.first,
    );

    expect(schedule.source, PrayerSource.device);
    expect(schedule.times[Prayer.fajr]!.hour, 5);
    expect(schedule.times[Prayer.fajr]!.minute, 11);
  });

  test('التاريخ الهجري من جدول أم القرى', () {
    final HijriDate rajab = HijriDate.fromGregorian(DateTime(2026, 12, 15));
    expect(rajab.day, 6);
    expect(rajab.month, 7);
    expect(rajab.year, 1448);

    final HijriDate eid = HijriDate.fromGregorian(DateTime(2026, 3, 20));
    expect(eid.day, 1);
    expect(eid.month, 10);
    expect(eid.year, 1447);
  });

  test('تعديل ±١ يحرّك التاريخ الهجري يومًا واحدًا', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();
    final SettingsController settings = SettingsController(store);
    final PrayerTimesController controller = PrayerTimesController(
      repository: FakePrayerTimesRepository(),
      settings: settings,
      clock: () => DateTime(2026, 12, 15, 8),
    );
    await controller.load();

    expect(controller.hijriLabel, '٦ رجب ١٤٤٨ هـ');

    await settings.setHijriOffset(1);
    controller.notifyListeners();
    expect(controller.hijriLabel, '٧ رجب ١٤٤٨ هـ');

    await settings.setHijriOffset(-1);
    controller.notifyListeners();
    expect(controller.hijriLabel, '٥ رجب ١٤٤٨ هـ');
  });
}
