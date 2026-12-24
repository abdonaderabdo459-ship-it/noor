import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/app/navigation/home_shell.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_theme.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/features/adhkar/data/datasources/adhkar_local_data_source.dart';
import 'package:noor/features/adhkar/data/repositories/adhkar_repository_impl.dart';
import 'package:noor/features/adhkar/presentation/controllers/adhkar_controller.dart';
import 'package:noor/features/adhkar/presentation/controllers/tasbeeh_controller.dart';
import 'package:noor/features/hadith/presentation/controllers/hadith_controller.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/quran/domain/repositories/quran_repository.dart';
import 'package:noor/features/quran/presentation/controllers/playback_controller.dart';
import 'package:noor/features/quran/presentation/controllers/quran_controller.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

/// نظام الألوان: شاشة الإعدادات في الوضع الداكن، والرئيسية بلون الزمرد.
void main() {
  setUpAll(() async {
    await _loadFonts();
  });

  testWidgets('settings screen dark', (WidgetTester tester) async {
    await _pump(tester, AppPalette.dark(accent: AppAccent.gold));
    await tester.tap(find.byIcon(Icons.grid_view_outlined));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('الإعدادات'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/settings_dark.png'),
    );

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -560));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/settings_dark_alerts.png'),
    );
  });

  testWidgets('home emerald', (WidgetTester tester) async {
    await _pump(tester, AppPalette.dark(accent: AppAccent.emerald));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/home_emerald.png'),
    );
  });
}

Future<void> _pump(WidgetTester tester, AppPalette palette) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);

  SharedPreferences.setMockInitialValues(<String, Object>{});
  final LocalStore store = await LocalStore.create();

  await tester.pumpWidget(
    MultiProvider(
      providers: <SingleChildWidget>[
        Provider<LocalStore>.value(value: store),
        ChangeNotifierProvider<SettingsController>(
          create: (_) => SettingsController(store),
        ),
        ChangeNotifierProvider<PrayerTimesController>(
          create: (BuildContext context) => PrayerTimesController(
            repository: FakePrayerTimesRepository(),
            settings: context.read<SettingsController>(),
            clock: () => DateTime(2026, 12, 15, 0, 32, 14),
          ),
        ),
        Provider<QuranRepository>(create: (_) => FakeQuranRepository()),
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
        theme: AppTheme.of(palette),
        locale: const Locale('ar'),
        supportedLocales: const <Locale>[Locale('ar')],
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (BuildContext context, Widget? child) {
          AppColors.bind(AppPalette.of(context));
          return Directionality(
            textDirection: TextDirection.rtl,
            child: child ?? const SizedBox.shrink(),
          );
        },
        home: const HomeShell(),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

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
        Future<ByteData>.value(ByteData.sublistView(iconFont.readAsBytesSync())),
      );
    await icons.load();
  }
}
