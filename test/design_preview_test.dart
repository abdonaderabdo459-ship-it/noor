import 'dart:io';

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/app/navigation/home_shell.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_theme.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/core/widgets/app_background.dart';
import 'package:noor/features/adhkar/data/datasources/adhkar_local_data_source.dart';
import 'package:noor/features/adhkar/data/repositories/adhkar_repository_impl.dart';
import 'package:noor/features/adhkar/presentation/controllers/adhkar_controller.dart';
import 'package:noor/features/adhkar/presentation/controllers/tasbeeh_controller.dart';
import 'package:noor/features/hadith/presentation/controllers/hadith_controller.dart';
import 'package:noor/features/adhkar/presentation/widgets/tasbeeh_ring.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/quran/presentation/controllers/playback_controller.dart';
import 'package:noor/features/quran/presentation/controllers/quran_controller.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:noor/features/qibla/presentation/pages/qibla_page.dart';

import 'support/fakes.dart';

/// لقطات تصميم للشاشات الأساسية، تُستخدم لمراجعة الشكل قبل البناء الكامل.
/// زر التبويب السفلي وحده، لأن نفس الأيقونة قد تظهر داخل الشاشة.
Finder _tab(IconData icon) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(icon),
    );

void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  testWidgets('prayer times computed on device', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();

    await tester.pumpWidget(
      _previewApp(store, deviceComputed: true),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/29_prayer_device_source.png'),
    );
  });

  testWidgets('1.3x font scale', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();

    await tester.pumpWidget(_previewApp(store));
    await tester.pump(const Duration(milliseconds: 400));

    final List<IconData> tabs = <IconData>[
      Icons.menu_book_outlined,
      Icons.auto_awesome_outlined,
      Icons.library_books_outlined,
      Icons.grid_view_rounded,
    ];
    for (final IconData tab in tabs) {
      final Finder target = _tab(tab);
      if (target.evaluate().isEmpty) {
        continue;
      }
      await tester.tap(target);
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.takeException(), isNull, reason: 'تجاوز في تبويب $tab');
    }

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/28_font_scale_13.png'),
    );
  });

  testWidgets('design mockups', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();

    await tester.pumpWidget(_previewApp(store));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/01_home.png'),
    );

    await tester.tap(_tab(Icons.menu_book_outlined));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/02_quran.png'),
    );

    await tester.tap(find.textContaining('م.ب').first);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/24_downloads.png'),
    );
    await tester.tap(find.byIcon(Icons.arrow_forward).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // شاشة القبلة ببوصلة ثابتة (اتجاه ٩٠ درجة).
    final BuildContext navContext = tester.element(find.byType(Scaffold).first);
    unawaited(
      Navigator.of(navContext).push(
        MaterialPageRoute<void>(
          builder: (_) => QiblaPage(compass: FakeCompassSource()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/25_qibla.png'),
    );
    await tester.tap(find.byIcon(Icons.arrow_forward).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    // القبلة على هاتف بلا بوصلة: تظهر الرسالة بعد المهلة.
    unawaited(
      Navigator.of(navContext).push(
        MaterialPageRoute<void>(
          builder: (_) => QiblaPage(compass: FakeCompassSource(silent: true)),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(seconds: 4));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/26_qibla_no_sensor.png'),
    );
    await tester.tap(find.byIcon(Icons.arrow_forward).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));

    await tester.tap(_tab(Icons.auto_awesome_outlined));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/03_adhkar.png'),
    );

    await tester.tap(find.text('السبحة'));
    await tester.pump(const Duration(milliseconds: 400));
    for (int i = 0; i < 17; i++) {
      await tester.tap(find.byType(TasbeehRing));
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/04_tasbeeh.png'),
    );

    await tester.tap(_tab(Icons.grid_view_outlined));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/05_more.png'),
    );
  });
}

Widget _previewApp(LocalStore store, {bool deviceComputed = false}) {
  return MultiProvider(
    providers: <SingleChildWidget>[
      Provider<LocalStore>.value(value: store),
      ChangeNotifierProvider<SettingsController>(
        create: (_) => SettingsController(store),
      ),
      ChangeNotifierProvider<PrayerTimesController>(
        create: (BuildContext context) => PrayerTimesController(
          repository: FakePrayerTimesRepository(
            source: deviceComputed ? PrayerSource.device : PrayerSource.api,
          ),
          settings: context.read<SettingsController>(),
          clock: () => DateTime(2026, 12, 15, 0, 32, 14),
        ),
      ),
      ChangeNotifierProvider<QuranController>(
        create: (_) => QuranController(
          repository: FakeQuranRepository(),
          localStore: store,
        ),
      ),
      ChangeNotifierProvider<PlaybackController>(
        create: (_) => FakePlaybackController(),
      ),
      ChangeNotifierProvider<AdhkarController>(
        create: (_) => AdhkarController(
          const AdhkarRepositoryImpl(AdhkarLocalDataSource()),
        ),
      ),
      ChangeNotifierProvider<TasbeehController>(
        create: (_) => TasbeehController(store),
      ),
      ChangeNotifierProvider<HadithController>(
        create: (_) => HadithController(FakeHadithRepository()),
      ),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (BuildContext context, Widget? child) => Directionality(
        textDirection: TextDirection.rtl,
        child: ColoredBox(
          color: AppColors.background,
          child: AppBackground(child: child ?? const SizedBox.shrink()),
        ),
      ),
      home: const HomeShell(),
    ),
  );
}

/// تحميل الخطوط المخصّصة وخط أيقونات Material داخل بيئة الاختبار.
Future<void> _loadFonts() async {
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
      ..addFont(
        Future<ByteData>.value(
          ByteData.sublistView(iconFont.readAsBytesSync()),
        ),
      );
    await icons.load();
  }
}
