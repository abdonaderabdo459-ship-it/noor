import 'dart:async';
import 'dart:io';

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
import 'package:noor/features/adhkar/presentation/widgets/adhkar_category_card.dart';
import 'package:noor/features/hadith/presentation/controllers/hadith_controller.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/prayer_times/presentation/widgets/city_picker_sheet.dart';
import 'package:noor/features/quran/presentation/controllers/playback_controller.dart';
import 'package:noor/features/quran/domain/repositories/quran_repository.dart';
import 'package:noor/features/quran/presentation/controllers/quran_controller.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/features/quran/presentation/widgets/reciter_card.dart';
import 'package:noor/features/quran/presentation/widgets/surah_list_panel.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support/fakes.dart';

/// لقطات الشاشات الداخلية الموجودة فعلًا في التطبيق (غير الخمس الأساسية).
/// كل لقطة تُؤخذ من نفس شجرة الواجهة الحقيقية بعد التنقّل إليها بالضغط.
/// زر التبويب السفلي وحده، لأن نفس الأيقونة قد تظهر داخل الشاشة.
Finder _tab(IconData icon) => find.descendant(
      of: find.byType(NavigationBar),
      matching: find.byIcon(icon),
    );

void main() {
  setUpAll(() async {
    await _loadFonts();
  });


  testWidgets('inner screens preview', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();

    await tester.pumpWidget(_previewApp(store));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump(const Duration(milliseconds: 300));

    // 06 — مكتبة الأحاديث (الأقسام).
    await tester.tap(_tab(Icons.library_books_outlined));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/06_hadith_categories.png'),
    );

    // 07 — قائمة أحاديث قسم.
    await tester.tap(find.text('القرآن الكريم وعلومه'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/07_hadith_list.png'),
    );

    // 08 — تفاصيل حديث.
    await tester.tap(find.text('خيركم من تعلم القرآن وعلمه'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/08_hadith_detail.png'),
    );

    await _back(tester);
    await _back(tester);

    // 09 — قراءة سورة (نص عثماني).
    await tester.tap(_tab(Icons.menu_book_outlined));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(
      find.descendant(
        of: find.byType(SurahListPanel),
        matching: find.text('الفاتحة'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/09_surah_reader.png'),
    );

    await _back(tester);

    // 10 — اختيار القارئ.
    await tester.tap(find.byType(ReciterCard));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/10_reciter_picker.png'),
    );

    await _back(tester);

    // 11 — باب أذكار واحد بعدّاد لكل ذكر.
    await tester.tap(_tab(Icons.auto_awesome_outlined));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.byType(AdhkarCategoryCard).first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 300));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/11_adhkar_category.png'),
    );

    await _back(tester);

    // 12 — ورقة اختيار المدينة وطريقة الحساب.
    await tester.tap(_tab(Icons.nightlight_outlined));
    await tester.pump(const Duration(milliseconds: 400));
    final BuildContext appContext = tester.element(find.byType(HomeShell));
    unawaited(
      showModalBottomSheet<void>(
        context: appContext,
        backgroundColor: Colors.transparent,
        isScrollControlled: true,
        builder: (_) => CityPickerSheet(
          selectedLocation: kPrayerLocations.first,
          selectedMethod: kCalculationMethods.first,
          onLocationSelected: (_) {},
          onMethodSelected: (_) {},
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/12_city_picker.png'),
    );
  });
}

/// رجوع للخلف عبر الملاح (زر الرجوع في AppBar عنوانه عربي فيتعذّر على pageBack).
Future<void> _back(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator).first).pop();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 700));
}

Widget _previewApp(LocalStore store) {
  return MultiProvider(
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
