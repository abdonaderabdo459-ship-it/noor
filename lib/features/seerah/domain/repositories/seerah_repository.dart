import 'package:noor/features/seerah/domain/entities/seerah_event.dart';

abstract interface class SeerahRepository {
  Future<List<SeerahEvent>> loadSeerah();
  Future<List<IslamicStory>> loadStories();
}
