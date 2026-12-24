import 'package:flutter/foundation.dart';
import 'package:noor/core/constants/prayer_coordinates.dart';
import 'package:noor/core/constants/prayer_locations.dart';
import 'package:noor/features/hadith/domain/entities/hadith.dart';
import 'package:noor/features/hadith/domain/repositories/hadith_repository.dart';
import 'package:noor/features/prayer_times/domain/entities/prayer_times.dart';
import 'package:noor/features/prayer_times/domain/repositories/prayer_times_repository.dart';
import 'package:noor/features/quran/data/services/download_cancel_token.dart';
import 'package:noor/features/qibla/data/compass_source.dart';
import 'package:noor/features/quran/domain/entities/ayah.dart';
import 'package:noor/features/quran/domain/entities/downloaded_surah.dart';
import 'package:noor/features/quran/domain/entities/reciter.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';
import 'package:noor/features/quran/domain/repositories/quran_repository.dart';
import 'package:noor/features/quran/presentation/controllers/playback_controller.dart';

/// مواقيت ثابتة للاختبارات ولقطات التصميم.
class FakePrayerTimesRepository implements PrayerTimesRepository {
  FakePrayerTimesRepository({this.source = PrayerSource.api});

  /// مصدر المواقيت الذي يُعلن عنه الكائن، لاختبار سطر «محسوبة على الهاتف».
  final PrayerSource source;

  @override
  Future<PrayerSchedule> scheduleFor({
    required DateTime date,
    required PrayerLocation location,
    required CalculationMethod method,
    int school = 0,
    PrayerCoordinates? coordinates,
  }) async {
    final DateTime base = DateTime(date.year, date.month, date.day);
    return PrayerSchedule(
      date: base,
      source: source,
      hijriLabel: '٦ رجب ١٤٤٨ هـ',
      times: <Prayer, DateTime>{
        Prayer.fajr: base.add(const Duration(hours: 5, minutes: 11)),
        Prayer.sunrise: base.add(const Duration(hours: 6, minutes: 43)),
        Prayer.dhuhr: base.add(const Duration(hours: 11, minutes: 50)),
        Prayer.asr: base.add(
          Duration(hours: school == 1 ? 15 : 14, minutes: 39),
        ),
        Prayer.maghrib: base.add(const Duration(hours: 16, minutes: 57)),
        Prayer.isha: base.add(const Duration(hours: 18, minutes: 20)),
      },
    );
  }
}

/// بيانات مصحف ثابتة: أول ثماني سور وثلاثة قرّاء.
class FakeQuranRepository implements QuranRepository {
  static const List<Surah> surahs = <Surah>[
    Surah(number: 1, name: 'الفاتحة', ayahCount: 7, revelationType: 'Meccan'),
    Surah(number: 2, name: 'البقرة', ayahCount: 286, revelationType: 'Medinan'),
    Surah(number: 3, name: 'آل عمران', ayahCount: 200, revelationType: 'Medinan'),
    Surah(number: 4, name: 'النساء', ayahCount: 176, revelationType: 'Medinan'),
    Surah(number: 5, name: 'المائدة', ayahCount: 120, revelationType: 'Medinan'),
    Surah(number: 6, name: 'الأنعام', ayahCount: 165, revelationType: 'Meccan'),
    Surah(number: 7, name: 'الأعراف', ayahCount: 206, revelationType: 'Meccan'),
    Surah(number: 8, name: 'الأنفال', ayahCount: 75, revelationType: 'Medinan'),
  ];

  static const List<Reciter> reciters = <Reciter>[
    Reciter(
      id: 1,
      name: 'ماهر المعيقلي',
      rewaya: 'حفص عن عاصم - مرتل',
      serverUrl: 'https://cdn.mp3quran.net/audio/maher/r1/',
      surahCount: 114,
    ),
    Reciter(
      id: 2,
      name: 'عبد الباسط عبد الصمد',
      rewaya: 'حفص عن عاصم - مرتل',
      serverUrl: 'https://cdn.mp3quran.net/audio/basit/r1/',
      surahCount: 114,
    ),
    Reciter(
      id: 3,
      name: 'محمود خليل الحصري',
      rewaya: 'حفص عن عاصم - مرتل',
      serverUrl: 'https://cdn.mp3quran.net/audio/husary/r1/',
      surahCount: 114,
    ),
  ];

  @override
  Future<List<Surah>> loadSurahs() async => surahs;

  @override
  Future<List<Reciter>> loadReciters() async => reciters;

  /// نص سورة الفاتحة بالرسم العثماني كما يرجعه alquran.cloud.
  static const List<Ayah> fatiha = <Ayah>[
    Ayah(number: 1, text: 'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'),
    Ayah(number: 2, text: 'ٱلْحَمْدُ لِلَّهِ رَبِّ ٱلْعَٰلَمِينَ'),
    Ayah(number: 3, text: 'ٱلرَّحْمَٰنِ ٱلرَّحِيمِ'),
    Ayah(number: 4, text: 'مَٰلِكِ يَوْمِ ٱلدِّينِ'),
    Ayah(number: 5, text: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ'),
    Ayah(number: 6, text: 'ٱهْدِنَا ٱلصِّرَٰطَ ٱلْمُسْتَقِيمَ'),
    Ayah(number: 7, text: 'صِرَٰطَ ٱلَّذِينَ أَنْعَمْتَ عَلَيْهِمْ غَيْرِ ٱلْمَغْضُوبِ عَلَيْهِمْ وَلَا ٱلضَّآلِّينَ'),
  ];

  @override
  Future<List<Ayah>> loadSurahAyahs(int surahNumber) async =>
      surahNumber == 1 ? fatiha : const <Ayah>[];

  @override
  Future<bool> isSurahDownloaded(Reciter reciter, int surahNumber) async =>
      surahNumber == 1;

  @override
  Future<String> downloadSurah(
    Reciter reciter,
    int surahNumber, {
    void Function(double progress)? onProgress,
    DownloadCancelToken? cancelToken,
  }) async {
    onProgress?.call(1);
    return '/tmp/$surahNumber.mp3';
  }

  @override
  Future<String?> localPathFor(Reciter reciter, int surahNumber) async =>
      surahNumber == 1 ? '/data/quran/$surahNumber.mp3' : null;

  @override
  Future<void> deleteDownload(Reciter reciter, int surahNumber) async {}

  @override
  Future<int> downloadedBytes() async => 4 * 1024 * 1024;

  @override
  Future<List<DownloadedSurah>> downloads() async => <DownloadedSurah>[
        DownloadedSurah(
          reciterKey: reciters.first.key,
          surahNumber: 1,
          bytes: 1024 * 1024,
        ),
        DownloadedSurah(
          reciterKey: reciters.first.key,
          surahNumber: 2,
          bytes: 3 * 1024 * 1024,
        ),
      ];

  @override
  Future<void> deleteAllDownloads() async {}
}

/// مشغّل وهمي يعرض سورة قيد التشغيل بدون لمس أي مكتبة صوت.
class FakePlaybackController extends PlaybackController {
  FakePlaybackController({PlaybackState? initial})
      : _state = initial ??
            PlaybackState(
              surah: FakeQuranRepository.surahs.first,
              reciter: FakeQuranRepository.reciters.first,
              playing: true,
              position: const Duration(minutes: 1, seconds: 12),
              duration: const Duration(minutes: 5, seconds: 4),
            );

  PlaybackState _state;

  /// آخر مسار محلي طُلب تشغيله، وآخر رابط شبكة.
  String? lastLocalPath;
  String? lastStreamUrl;

  @override
  PlaybackState get state => _state;

  @override
  Future<void> play({
    required Surah surah,
    required Reciter reciter,
    String? localPath,
  }) async {
    lastLocalPath = localPath;
    lastStreamUrl = localPath == null ? reciter.audioUrlFor(surah.number) : null;
    _state = PlaybackState(surah: surah, reciter: reciter, playing: true);
    notifyListeners();
  }

  @override
  Future<void> seek(Duration position) async {
    _state = _state.copyWith(position: position);
    notifyListeners();
  }

  @override
  Future<void> stop() async {
    _state = const PlaybackState();
    notifyListeners();
  }

  @override
  Future<void> toggle() async {
    _state = _state.copyWith(playing: !_state.playing);
    notifyListeners();
  }

  @override
  void dispose() {
    debugPrint('FakePlaybackController disposed');
    super.dispose();
  }
}

/// بوصلة ثابتة للاختبارات: اتجاه معروف بلا حساسات.
class FakeCompassSource implements CompassSource {
  FakeCompassSource({this.heading = 90, this.accuracy = 5, this.silent = false});

  final double heading;
  final double accuracy;

  /// بلا أي قراءة: هاتف بلا بوصلة.
  final bool silent;

  @override
  Stream<CompassReading> get readings => silent
      ? const Stream<CompassReading>.empty()
      : Stream<CompassReading>.value(
          CompassReading(heading: heading, accuracyDegrees: accuracy),
        );

  @override
  void dispose() {}
}

/// أقسام أحاديث ثابتة للاختبارات ولقطات التصميم.
class FakeHadithRepository implements HadithRepository {
  static const List<HadithCategory> categories = <HadithCategory>[
    HadithCategory(id: 1, title: 'القرآن الكريم وعلومه', count: 197),
    HadithCategory(id: 3, title: 'العقيدة', count: 725),
    HadithCategory(id: 4, title: 'الفقه وأصوله', count: 1820),
    HadithCategory(id: 5, title: 'الفضائل والآداب', count: 1022),
  ];

  @override
  Future<List<HadithCategory>> loadCategories() async => categories;

  /// عناوين حقيقية من قسم «القرآن الكريم وعلومه» في خدمة hadeethenc.
  static const List<HadithSummary> summaries = <HadithSummary>[
    HadithSummary(
      id: 5907,
      title: 'تعاهدوا هذا القرآن، فوالذي نفس محمد بيده لهو أشد تفلتا من الإبل في عقلها',
    ),
    HadithSummary(id: 5913, title: 'خيركم من تعلم القرآن وعلمه'),
    HadithSummary(
      id: 6208,
      title: 'لا تجعلوا بيوتكم مقابر، إن الشيطان ينفر من البيت الذي تقرأ فيه سورة البقرة',
    ),
    HadithSummary(
      id: 6274,
      title: 'من قرأ بالآيتين من آخر سورة البقرة في ليلة كفتاه',
    ),
    HadithSummary(
      id: 6275,
      title: 'من قرأ حرفا من كتاب الله فله به حسنة، والحسنة بعشر أمثالها',
    ),
  ];

  @override
  Future<HadithPageResult> loadCategoryPage({
    required int categoryId,
    required int page,
  }) async => HadithPageResult(
    items: summaries,
    lastPage: 1,
    totalItems: summaries.length,
  );

  @override
  Future<Hadith> loadHadith(int id) async => const Hadith(
    id: 5913,
    title: 'خيركم من تعلم القرآن وعلمه',
    text:
        'عن عثمان رضي الله عنه عن النبي صلى الله عليه وسلم قال: «خَيْرُكُمْ مَنْ تَعَلَّمَ الْقُرْآنَ وَعَلَّمَهُ».',
    grade: 'صحيح',
    attribution: 'رواه البخاري',
    explanation:
        'يُخْبِرُ النبيُّ صلى الله عليه وسلم أنَّ أفضلَ المسلمين وأعلاهم عند الله درجة: مَن تَعَلَّم القرآنَ، تلاوةً وحفظًا وترتيلًا وفقهًا وتفسيرًا، وعَلَّمَ غيرَه ما عنده من علوم القرآن مع عَمَلِهِ به.',
    reference: 'صحيح البخاري (6/ 192) (5027).',
  );
}
