import 'package:noor/features/adhkar/domain/entities/dhikr.dart';

/// تحويل بيانات الأذكار المضمّنة في الأصول.
abstract final class AdhkarCategoryModel {
  static AdhkarCategory fromJson(Map<String, dynamic> json) => AdhkarCategory(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: (json['title'] ?? '').toString(),
    items: ((json['items'] as List<dynamic>?) ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(
          (Map<String, dynamic> item) => Dhikr(
            text: (item['text'] ?? '').toString(),
            repeatCount: (item['count'] as num?)?.toInt() ?? 1,
          ),
        )
        .toList(growable: false),
  );
}
