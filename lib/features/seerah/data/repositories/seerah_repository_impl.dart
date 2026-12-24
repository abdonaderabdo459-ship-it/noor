import 'package:noor/features/seerah/data/datasources/seerah_local_data_source.dart';
import 'package:noor/features/seerah/domain/entities/seerah_event.dart';
import 'package:noor/features/seerah/domain/repositories/seerah_repository.dart';

class SeerahRepositoryImpl implements SeerahRepository {
  const SeerahRepositoryImpl(this._localDataSource);

  final SeerahLocalDataSource _localDataSource;

  @override
  Future<List<SeerahEvent>> loadSeerah() => _localDataSource.loadSeerah();

  @override
  Future<List<IslamicStory>> loadStories() => _localDataSource.loadStories();
}
