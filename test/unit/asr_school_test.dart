import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fakes.dart';

void main() {
  test('اختيار مذهب الحنفي يصل إلى حساب المواقيت ويؤخّر العصر', () async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();
    final SettingsController settings = SettingsController(store);
    final PrayerTimesController controller = PrayerTimesController(
      repository: FakePrayerTimesRepository(),
      settings: settings,
      clock: () => DateTime(2026, 12, 15, 1),
    );
    addTearDown(controller.dispose);

    await controller.load();
    expect(controller.today!.times[Prayer.asr]!.hour, 14);

    await settings.setAsrHanafi(enabled: true);
    await controller.reloadForNewSettings();
    expect(controller.today!.times[Prayer.asr]!.hour, 15);
  });
}
