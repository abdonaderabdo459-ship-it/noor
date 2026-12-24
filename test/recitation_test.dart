import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_theme.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/features/recitation/presentation/controllers/recitation_controller.dart';
import 'package:noor/features/recitation/presentation/pages/recitation_page.dart';
import 'package:noor/features/settings/presentation/controllers/settings_controller.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import 'package:shared_preferences/shared_preferences.dart';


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

  testWidgets('recitation screen', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final LocalStore store = await LocalStore.create();
    final SettingsController settings = SettingsController(store);

    await tester.pumpWidget(
      MultiProvider(
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<SettingsController>.value(value: settings),
          ChangeNotifierProvider<RecitationController>(
            create: (_) => RecitationController(),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
          home: Builder(
            builder: (BuildContext context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: RecitationPage(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/recitation.png'),
    );
  });

  testWidgets('recording in progress', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1200);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
        home: Builder(
          builder: (BuildContext context) => Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: RecorderPanel(
                    isRecording: true,
                    elapsed: const Duration(minutes: 1, seconds: 5),
                    permissionDenied: false,
                    onTap: () {},
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/recitation_recording.png'),
    );
  });
}
