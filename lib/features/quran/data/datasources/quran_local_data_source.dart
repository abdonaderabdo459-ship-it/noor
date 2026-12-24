import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:noor/features/quran/data/models/surah_model.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';

/// قراءة بيانات المصحف المضمّنة داخل التطبيق (تعمل بدون إنترنت).
class QuranLocalDataSource {
  const QuranLocalDataSource();

  static const String _surahsAsset = 'assets/data/surahs.json';

  Future<List<Surah>> loadSurahs() async {
    final String raw = await rootBundle.loadString(_surahsAsset);
    final List<dynamic> items = jsonDecode(raw) as List<dynamic>;
    return items
        .whereType<Map<String, dynamic>>()
        .map(SurahModel.fromJson)
        .toList(growable: false);
  }
}
