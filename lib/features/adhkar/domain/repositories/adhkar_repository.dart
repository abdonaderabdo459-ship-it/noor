import 'package:noor/features/adhkar/domain/entities/dhikr.dart';

/// عقد الوصول لأبواب الأذكار.
abstract interface class AdhkarRepository {
  Future<List<AdhkarCategory>> loadCategories();
}
