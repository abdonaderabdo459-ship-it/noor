import 'package:flutter/foundation.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart';
import 'package:noor/features/seerah/domain/entities/seerah_event.dart';
import 'package:noor/features/seerah/domain/repositories/seerah_repository.dart';

/// حالة السيرة والقصص: تُحمَّل مرة واحدة من الملفات المضمّنة.
class SeerahController extends ChangeNotifier {
  SeerahController(this._repository);

  final SeerahRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  List<SeerahEvent> _seerah = <SeerahEvent>[];
  List<IslamicStory> _stories = <IslamicStory>[];

  ViewStatus get status => _status;
  List<SeerahEvent> get seerah => _seerah;
  List<IslamicStory> get stories => _stories;

  Future<void> load() async {
    if (_status == ViewStatus.ready) {
      return;
    }
    _status = ViewStatus.loading;
    notifyListeners();
    _seerah = await _repository.loadSeerah();
    _stories = await _repository.loadStories();
    _status = ViewStatus.ready;
    notifyListeners();
  }
}
