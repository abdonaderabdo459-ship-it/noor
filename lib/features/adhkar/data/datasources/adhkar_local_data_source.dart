import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:noor/features/adhkar/data/models/adhkar_category_model.dart';
import 'package:noor/features/adhkar/domain/entities/dhikr.dart';

/// الأذكار مضمّنة داخل التطبيق، فتعمل بدون إنترنت.
class AdhkarLocalDataSource {
  const AdhkarLocalDataSource();

  static const String _asset = 'assets/data/adhkar.json';

  Future<List<AdhkarCategory>> loadCategories() async {
    final String raw = await rootBundle.loadString(_asset);
    final List<dynamic> items = jsonDecode(raw) as List<dynamic>;
    return items
        .whereType<Map<String, dynamic>>()
        .map(AdhkarCategoryModel.fromJson)
        .toList(growable: false);
  }
}
