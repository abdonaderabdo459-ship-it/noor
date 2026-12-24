import 'package:noor/features/adhkar/data/datasources/adhkar_local_data_source.dart';
import 'package:noor/features/adhkar/domain/entities/dhikr.dart';
import 'package:noor/features/adhkar/domain/repositories/adhkar_repository.dart';

class AdhkarRepositoryImpl implements AdhkarRepository {
  const AdhkarRepositoryImpl(this._localDataSource);

  final AdhkarLocalDataSource _localDataSource;

  @override
  Future<List<AdhkarCategory>> loadCategories() =>
      _localDataSource.loadCategories();
}
