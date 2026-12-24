import 'package:noor/core/constants/api_endpoints.dart';
import 'package:noor/core/network/api_client.dart';
import 'package:noor/features/hadith/data/models/hadith_models.dart';
import 'package:noor/features/hadith/domain/entities/hadith.dart';

/// قراءة الأحاديث من خدمة hadeethenc.
class HadithRemoteDataSource {
  const HadithRemoteDataSource(this._apiClient);

  final ApiClient _apiClient;

  Future<List<HadithCategory>> fetchCategories() async {
    final dynamic response = await _apiClient.getJson(
      ApiEndpoints.hadithCategories(),
    );
    if (response is! List<dynamic>) {
      throw const ApiException('تعذّر تحميل أقسام الأحاديث.');
    }
    return HadithModels.categoriesFrom(response);
  }

  Future<HadithPageResult> fetchPage({
    required int categoryId,
    required int page,
  }) async {
    final dynamic response = await _apiClient.getJson(
      ApiEndpoints.hadithList(categoryId: categoryId, page: page),
    );
    if (response is! Map<String, dynamic>) {
      throw const ApiException('تعذّر تحميل الأحاديث.');
    }
    return HadithModels.pageFrom(response);
  }

  Future<Hadith> fetchHadith(int id) async {
    final dynamic response = await _apiClient.getJson(
      ApiEndpoints.hadithDetails(id),
    );
    if (response is! Map<String, dynamic>) {
      throw const ApiException('تعذّر تحميل الحديث.');
    }
    return HadithModels.fromJson(response);
  }
}
