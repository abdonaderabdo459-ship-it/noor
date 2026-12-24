import 'package:flutter/foundation.dart';
import 'package:noor/features/adhkar/domain/entities/dhikr.dart';
import 'package:noor/features/adhkar/domain/repositories/adhkar_repository.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart'
    show ViewStatus;

/// يحمّل أبواب الأذكار مرة واحدة ويحفظ البحث.
class AdhkarController extends ChangeNotifier {
  AdhkarController(this._repository);

  final AdhkarRepository _repository;

  ViewStatus _status = ViewStatus.initial;
  List<AdhkarCategory> _categories = const <AdhkarCategory>[];
  String _query = '';

  ViewStatus get status => _status;
  List<AdhkarCategory> get categories => _categories;
  String get query => _query;

  List<AdhkarCategory> get visibleCategories {
    if (_query.trim().isEmpty) {
      return _categories;
    }
    final String needle = _query.trim();
    return _categories.where((AdhkarCategory category) {
      if (category.title.contains(needle)) {
        return true;
      }
      return category.items.any((Dhikr dhikr) => dhikr.text.contains(needle));
    }).toList(growable: false);
  }

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> load() async {
    if (_status == ViewStatus.loading || _status == ViewStatus.ready) {
      return;
    }
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      _categories = await _repository.loadCategories();
      _status = ViewStatus.ready;
    } on Exception catch (error) {
      debugPrint('تعذّر تحميل الأذكار: $error');
      _status = ViewStatus.error;
    }

    notifyListeners();
  }
}
