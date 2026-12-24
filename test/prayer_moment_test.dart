import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_theme.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/prayer_times/presentation/pages/prayer_moment_page.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

/// شاشة لحظة الصلاة كما تظهر عند الضغط على إشعار الأذان.
void main() {
  setUpAll(() async {
    final FontLoader almarai = FontLoader('Almarai')
      ..addFont(rootBundle.load('assets/fonts/Almarai-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Almarai-Bold.ttf'))
      ..addFont(rootBundle.load('assets/fonts/Almarai-ExtraBold.ttf'));
    await almarai.load();
    final FontLoader amiri = FontLoader('Amiri')
      ..addFont(rootBundle.load('assets/fonts/Amiri-Regular.ttf'));
    await amiri.load();
    final FontLoader naskh = FontLoader('ScheherazadeNew')
      ..addFont(rootBundle.load('assets/fonts/ScheherazadeNew-Regular.ttf'))
      ..addFont(rootBundle.load('assets/fonts/ScheherazadeNew-Bold.ttf'));
    await naskh.load();
    final String flutterRoot = Platform.environment['FLUTTER_ROOT'] ?? '';
    final File iconFont = File(
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (iconFont.existsSync()) {
      final FontLoader icons = FontLoader('MaterialIcons')
        ..addFont(Future<ByteData>.value(
          ByteData.sublistView(iconFont.readAsBytesSync()),
        ));
      await icons.load();
    }
  });

  testWidgets('prayer moment screen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();
    final SettingsController settings = SettingsController(store);
    final PrayerTimesController prayerTimes = PrayerTimesController(
      repository: FakePrayerTimesRepository(),
      settings: settings,
      clock: () => DateTime(2026, 12, 15, 0, 32, 14),
    );
    addTearDown(prayerTimes.dispose);
    await prayerTimes.load();

    await tester.pumpWidget(
      MultiProvider(
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<SettingsController>.value(value: settings),
          ChangeNotifierProvider<PrayerTimesController>.value(
            value: prayerTimes,
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
          home: Builder(
            builder: (BuildContext context) => Directionality(
              textDirection: TextDirection.rtl,
              child: PrayerMomentPage(
                prayer: Prayer.fajr,
                time: prayerTimes.today!.times[Prayer.fajr]!,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/prayer_moment.png'),
    );
  });
}
