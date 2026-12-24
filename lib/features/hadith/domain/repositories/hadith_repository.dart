import 'package:noor/features/hadith/domain/entities/hadith.dart';

/// عقد الوصول لمكتبة الأحاديث.
abstract interface class HadithRepository {
  Future<List<HadithCategory>> loadCategories();

  Future<HadithPageResult> loadCategoryPage({
    required int categoryId,
    required int page,
  });

  Future<Hadith> loadHadith(int id);
}
