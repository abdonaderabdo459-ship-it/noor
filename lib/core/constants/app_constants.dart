/// ثوابت التطبيق العامة.
abstract final class AppConstants {
  static const String appName = 'نور';
  static const String appTagline = 'رفيقك اليومي للقرآن والذكر';
  static const String appVersion = '1.0.0';

  /// مفاتيح التخزين المحلي (كل حالة التطبيق على الجهاز فقط).
  static const String keyCityId = 'settings.city_id';
  static const String keyMethodId = 'settings.method_id';
  static const String keyAdhanEnabled = 'settings.adhan_enabled';
  static const String keyAppearance = 'settings.appearance';
  static const String keyAccent = 'settings.accent';
  static const String keyAmoled = 'settings.amoled';
  static const String keyAsrHanafi = 'settings.asr_hanafi';
  static const String keyUseLocation = 'settings.use_location';
  static const String keyHijriOffset = 'settings.hijri_offset';
  static const String keyMicDisclosureShown = 'recitation.mic_disclosure_shown';
  static const String keyLatitude = 'settings.latitude';
  static const String keyLongitude = 'settings.longitude';
  static const String keyHasCoordinates = 'settings.has_coordinates';
  static const String keyMuezzin = 'settings.muezzin';
  static const String keySalawatEnabled = 'settings.salawat_enabled';
  static const String keySalawatMinutes = 'settings.salawat_minutes';
  static const String keyTasbeehPreset = 'tasbeeh.preset_id';
  static const String keyTasbeehTarget = 'tasbeeh.target';
  static const String keyTasbeehDailyCount = 'tasbeeh.daily_count';
  static const String keyTasbeehDailyDate = 'tasbeeh.daily_date';
  static const String keyLastReciterId = 'quran.last_reciter_id';
  static const String keyLastSurahNumber = 'quran.last_surah';
}
