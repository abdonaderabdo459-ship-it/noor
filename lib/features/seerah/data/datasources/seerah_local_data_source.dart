import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:noor/features/seerah/domain/entities/seerah_event.dart';

/// يقرأ محطات السيرة والقصص من ملفات JSON مضمّنة داخل التطبيق.
class SeerahLocalDataSource {
  const SeerahLocalDataSource();

  Future<List<SeerahEvent>> loadSeerah() async {
    final String raw = await rootBundle.loadString('assets/data/seerah.json');
    final List<dynamic> items = jsonDecode(raw) as List<dynamic>;
    return items
        .map((dynamic item) =>
            SeerahEvent.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<IslamicStory>> loadStories() async {
    final String raw = await rootBundle.loadString('assets/data/stories.json');
    final List<dynamic> items = jsonDecode(raw) as List<dynamic>;
    return items
        .map((dynamic item) =>
            IslamicStory.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
