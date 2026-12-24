/// عناوين الخدمات الخارجية التي يعتمد عليها التطبيق.
abstract final class ApiEndpoints {
  static const String _aladhanBase = 'https://api.aladhan.com/v1';
  static const String _quranCloudBase = 'https://api.alquran.cloud/v1';
  static const String _mp3QuranBase = 'https://mp3quran.net/api/v3';
  static const String _hadithBase = 'https://hadeethenc.com/api/v1';

  /// مواقيت الصلاة ليوم محدد حسب المدينة وطريقة الحساب.
  static Uri prayerTimings({
    required DateTime date,
    required String city,
    required String country,
    required int methodId,
    int school = 0,
  }) {
    final String day = _twoDigits(date.day);
    final String month = _twoDigits(date.month);
    return Uri.parse(
      '$_aladhanBase/timingsByCity/$day-$month-${date.year}',
    ).replace(
      queryParameters: <String, String>{
        'city': city,
        'country': country,
        'method': '$methodId',
        'school': '$school',
      },
    );
  }

  /// مواقيت الصلاة بإحداثيات دقيقة (مسار «استخدم موقعي»).
  static Uri prayerTimingsByCoords({
    required DateTime date,
    required double latitude,
    required double longitude,
    required int methodId,
    int school = 0,
  }) {
    final String day = _twoDigits(date.day);
    final String month = _twoDigits(date.month);
    return Uri.parse(
      '$_aladhanBase/timings/$day-$month-${date.year}',
    ).replace(
      queryParameters: <String, String>{
        'latitude': latitude.toStringAsFixed(5),
        'longitude': longitude.toStringAsFixed(5),
        'method': '$methodId',
        'school': '$school',
      },
    );
  }

  /// قائمة القرّاء مع روابط سيرفرات السور.
  static Uri reciters({String language = 'ar'}) =>
      Uri.parse('$_mp3QuranBase/reciters').replace(
        queryParameters: <String, String>{'language': language},
      );

  /// نص سورة كاملة بالرسم العثماني.
  static Uri surahText(int surahNumber) =>
      Uri.parse('$_quranCloudBase/surah/$surahNumber/quran-uthmani');

  /// أقسام مكتبة الأحاديث.
  static Uri hadithCategories({String language = 'ar'}) =>
      Uri.parse('$_hadithBase/categories/roots/').replace(
        queryParameters: <String, String>{'language': language},
      );

  /// صفحة من أحاديث قسم معيّن.
  static Uri hadithList({
    required int categoryId,
    required int page,
    int perPage = 20,
    String language = 'ar',
  }) =>
      Uri.parse('$_hadithBase/hadeeths/list/').replace(
        queryParameters: <String, String>{
          'language': language,
          'category_id': '$categoryId',
          'page': '$page',
          'per_page': '$perPage',
        },
      );

  /// تفاصيل حديث واحد.
  static Uri hadithDetails(int hadithId, {String language = 'ar'}) =>
      Uri.parse('$_hadithBase/hadeeths/one/').replace(
        queryParameters: <String, String>{
          'language': language,
          'id': '$hadithId',
        },
      );

  static String _twoDigits(int value) => value.toString().padLeft(2, '0');
}
