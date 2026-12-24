import 'package:noor/features/hadith/data/datasources/hadith_remote_data_source.dart';
import 'package:noor/features/hadith/domain/entities/hadith.dart';
import 'package:noor/features/hadith/domain/repositories/hadith_repository.dart';

class HadithRepositoryImpl implements HadithRepository {
  const HadithRepositoryImpl(this._remoteDataSource);

  final HadithRemoteDataSource _remoteDataSource;

  @override
  Future<List<HadithCategory>> loadCategories() =>
      _remoteDataSource.fetchCategories();

  @override
  Future<HadithPageResult> loadCategoryPage({
    required int categoryId,
    required int page,
  }) =>
      _remoteDataSource.fetchPage(categoryId: categoryId, page: page);

  @override
  Future<Hadith> loadHadith(int id) => _remoteDataSource.fetchHadith(id);
}
