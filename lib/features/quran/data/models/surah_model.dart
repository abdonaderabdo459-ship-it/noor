import 'package:noor/features/quran/domain/entities/surah.dart';

/// تحويل بيانات السور القادمة من الخدمة أو ملف الأصول.
abstract final class SurahModel {
  static Surah fromJson(Map<String, dynamic> json) => Surah(
    number: (json['number'] as num?)?.toInt() ?? 0,
    name: _cleanName((json['name'] ?? '').toString()),
    ayahCount: (json['ayahCount'] as num?)?.toInt() ?? 0,
    revelationType: (json['revelationType'] ?? '').toString(),
  );

  /// أسماء الخدمة تبدأ بـ «سُورَةُ» وتستخدم ألف وصل، ننظّفها للعرض.
  static String _cleanName(String raw) {
    final String name = raw.replaceAll('سُورَةُ ', '').replaceAll('ٱ', 'ا').trim();
    if (name.isEmpty) {
      return raw;
    }
    return name;
  }
}
