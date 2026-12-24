import 'package:noor/features/quran/domain/entities/reciter.dart';

/// تحويل رد mp3quran إلى قائمة قرّاء. كل رواية تظهر كقارئ مستقل.
abstract final class ReciterModel {
  static List<Reciter> fromMp3Quran(Map<String, dynamic> json) {
    final List<dynamic> reciters =
        (json['reciters'] as List<dynamic>?) ?? <dynamic>[];
    final List<Reciter> result = <Reciter>[];

    for (final dynamic item in reciters) {
      if (item is! Map<String, dynamic>) {
        continue;
      }
      final String name = (item['name'] ?? '').toString();
      final List<dynamic> moshafs =
          (item['moshaf'] as List<dynamic>?) ?? <dynamic>[];
      for (final dynamic moshaf in moshafs) {
        if (moshaf is! Map<String, dynamic>) {
          continue;
        }
        final int surahCount = (moshaf['surah_total'] as num?)?.toInt() ?? 0;
        final String server = (moshaf['server'] ?? '').toString();
        if (surahCount < 114 || server.isEmpty) {
          continue;
        }
        result.add(
          Reciter(
            id: (item['id'] as num?)?.toInt() ?? 0,
            name: name,
            rewaya: (moshaf['name'] ?? '').toString(),
            serverUrl: server.endsWith('/') ? server : '$server/',
            surahCount: surahCount,
          ),
        );
      }
    }

    result.sort((Reciter a, Reciter b) => a.name.compareTo(b.name));
    return result;
  }
}
