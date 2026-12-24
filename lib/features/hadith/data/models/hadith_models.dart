import 'package:noor/features/hadith/domain/entities/hadith.dart';

/// تحويل ردود خدمة hadeethenc إلى كائنات التطبيق.
abstract final class HadithModels {
  static List<HadithCategory> categoriesFrom(List<dynamic> json) {
    return json.whereType<Map<String, dynamic>>().map((Map<String, dynamic> item) {
      return HadithCategory(
        id: int.tryParse('${item['id']}') ?? 0,
        title: (item['title'] ?? '').toString(),
        count: int.tryParse('${item['hadeeths_count']}') ?? 0,
      );
    }).toList(growable: false);
  }

  static HadithPageResult pageFrom(Map<String, dynamic> json) {
    final List<dynamic> data = (json['data'] as List<dynamic>?) ?? <dynamic>[];
    final Map<String, dynamic> meta =
        (json['meta'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    return HadithPageResult(
      items: data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> item) {
        return HadithSummary(
          id: int.tryParse('${item['id']}') ?? 0,
          title: (item['title'] ?? '').toString(),
        );
      }).toList(growable: false),
      lastPage: int.tryParse('${meta['last_page']}') ?? 1,
      totalItems: int.tryParse('${meta['total_items']}') ?? 0,
    );
  }

  static Hadith fromJson(Map<String, dynamic> json) => Hadith(
    id: int.tryParse('${json['id']}') ?? 0,
    title: (json['title'] ?? '').toString(),
    text: (json['hadeeth'] ?? '').toString(),
    grade: (json['grade'] ?? '').toString(),
    attribution: (json['attribution'] ?? '').toString(),
    explanation: (json['explanation'] ?? '').toString(),
    reference: (json['reference'] ?? '').toString(),
  );
}
