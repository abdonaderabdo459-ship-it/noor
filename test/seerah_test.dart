import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_theme.dart';
import 'package:noor/features/seerah/data/datasources/seerah_local_data_source.dart';
import 'package:noor/features/seerah/domain/entities/seerah_event.dart';
import 'package:noor/features/seerah/data/repositories/seerah_repository_impl.dart';
import 'package:noor/features/seerah/presentation/controllers/seerah_controller.dart';
import 'package:noor/features/seerah/presentation/pages/seerah_page.dart';
import 'package:noor/features/seerah/presentation/pages/story_detail_page.dart';
import 'package:noor/features/seerah/presentation/pages/sources_page.dart';
import 'package:noor/features/seerah/presentation/pages/stories_page.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';

/// السيرة والقصص بمحتواهما الحقيقي المضمّن في التطبيق.
late List<SeerahEvent> _seerahData;
late List<IslamicStory> _storiesData;

void _noop() {}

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
    const SeerahLocalDataSource source = SeerahLocalDataSource();
    _seerahData = await source.loadSeerah();
    _storiesData = await source.loadStories();
  });

  testWidgets('seerah and stories', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiProvider(
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<SeerahController>(
            create: (_) => SeerahController(
              const SeerahRepositoryImpl(SeerahLocalDataSource()),
            ),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
          home: Builder(
            builder: (BuildContext context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: SeerahPage(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/13_seerah.png'),
    );

    await tester.pumpWidget(
      MultiProvider(
        providers: <SingleChildWidget>[
          ChangeNotifierProvider<SeerahController>(
            create: (_) => SeerahController(
              const SeerahRepositoryImpl(SeerahLocalDataSource()),
            ),
          ),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
          home: Builder(
            builder: (BuildContext context) => const Directionality(
              textDirection: TextDirection.rtl,
              child: StoriesPage(),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/14_stories.png'),
    );
  });

  testWidgets('sourced detail pages', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final SeerahEvent revelation =
        _seerahData.firstWhere((SeerahEvent e) => e.title == 'نزول الوحي');
    final IslamicStory cave =
        _storiesData.firstWhere((IslamicStory s) => s.title == 'أصحاب الكهف');

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StoryDetailPage(
            title: revelation.title,
            meta: revelation.period,
            body: revelation.summary,
            quote: revelation.quote,
            source: revelation.source,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/15_seerah_detail.png'),
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
        home: const Directionality(
          textDirection: TextDirection.rtl,
          child: SourcesPage(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/22_sources.png'),
    );

    final IslamicStory yusuf =
        _storiesData.firstWhere((IslamicStory s) => s.title == 'يوسف عليه السلام');
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StoryDetailPage(
            title: yusuf.title,
            meta: yusuf.subtitle,
            body: yusuf.body,
            quote: yusuf.quote,
            quoteRef: yusuf.quoteRef,
            source: yusuf.source,
            next: DetailNeighbour(title: 'موسى وفرعون', onOpen: _noop),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/21_story_yusuf.png'),
    );

    final SeerahEvent badr =
        _seerahData.firstWhere((SeerahEvent e) => e.title == 'غزوة بدر الكبرى');
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StoryDetailPage(
            title: badr.title,
            meta: badr.period,
            body: badr.summary,
            quote: badr.quote,
            source: badr.source,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/20_seerah_badr.png'),
    );

    final SeerahEvent wafat =
        _seerahData.firstWhere((SeerahEvent e) => e.title == 'الوفاة');
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StoryDetailPage(
            title: wafat.title,
            meta: wafat.period,
            body: wafat.summary,
            quote: wafat.quote,
            source: wafat.source,
            previous: DetailNeighbour(
                title: 'حجة الوداع', onOpen: _noop),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/19_seerah_wafat.png'),
    );

    final SeerahEvent hijrah =
        _seerahData.firstWhere((SeerahEvent e) => e.title == 'الهجرة إلى المدينة');
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StoryDetailPage(
            title: hijrah.title,
            meta: hijrah.period,
            body: hijrah.summary,
            quote: hijrah.quote,
            source: hijrah.source,
            previous: const DetailNeighbour(title: 'الإسراء والمعراج', onOpen: _noop),
            next: const DetailNeighbour(title: 'غزوة بدر الكبرى', onOpen: _noop),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/18_seerah_hijrah.png'),
    );

    // نزول الوحي كاملًا في صفحة عالية، ليظهر المقطع كله بلا تمرير.
    tester.view.physicalSize = const Size(1080, 7200);
    tester.view.devicePixelRatio = 3;
    final SeerahEvent wahy =
        _seerahData.firstWhere((SeerahEvent e) => e.title == 'نزول الوحي');
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StoryDetailPage(
            title: wahy.title,
            meta: wahy.period,
            body: wahy.summary,
            quote: wahy.quote,
            source: wahy.source,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/23_wahy_full.png'),
    );
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;

    final SeerahEvent jahr =
        _seerahData.firstWhere((SeerahEvent e) => e.title == 'الجهر بالدعوة');
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StoryDetailPage(
            title: jahr.title,
            meta: jahr.period,
            body: jahr.summary,
            quote: jahr.quote,
            source: jahr.source,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/17_seerah_jahr.png'),
    );

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.of(AppPalette.dark(accent: AppAccent.gold)),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: StoryDetailPage(
            title: cave.title,
            meta: cave.subtitle,
            body: cave.body,
            quote: cave.quote,
            quoteRef: cave.quoteRef,
            source: cave.source,
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/16_story_detail.png'),
    );
  });
}
