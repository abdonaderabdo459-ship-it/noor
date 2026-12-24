import 'package:flutter/foundation.dart';
import 'package:noor/core/utils/error_text.dart';
import 'package:noor/features/hadith/domain/entities/hadith.dart';
import 'package:noor/features/hadith/domain/repositories/hadith_repository.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart'
    show ViewStatus;

/// حالة مكتبة الأحاديث: الأقسام، وقائمة الأحاديث داخل القسم مع الترقيم.
class HadithController extends ChangeNotifier {
  HadithController(this._repository);

  final HadithRepository _repository;

  ViewStatus _categoriesStatus = ViewStatus.initial;
  List<HadithCategory> _categories = const <HadithCategory>[];
  String? _errorMessage;

  HadithCategory? _category;
  ViewStatus _listStatus = ViewStatus.initial;
  List<HadithSummary> _items = const <HadithSummary>[];
  int _page = 0;
  int _lastPage = 1;
  bool _loadingMore = false;

  ViewStatus get categoriesStatus => _categoriesStatus;
  List<HadithCategory> get categories => _categories;
  String? get errorMessage => _errorMessage;

  HadithCategory? get category => _category;
  ViewStatus get listStatus => _listStatus;
  List<HadithSummary> get items => _items;
  bool get hasMore => _page < _lastPage;
  bool get loadingMore => _loadingMore;

  Future<void> loadCategories() async {
    if (_categoriesStatus == ViewStatus.ready ||
        _categoriesStatus == ViewStatus.loading) {
      return;
    }
    _categoriesStatus = ViewStatus.loading;
    notifyListeners();

    try {
      _categories = await _repository.loadCategories();
      _categoriesStatus = ViewStatus.ready;
    } on Exception catch (error) {
      _errorMessage = readableNetworkError(error);
      _categoriesStatus = ViewStatus.error;
    }

    notifyListeners();
  }

  /// فتح قسم جديد وبدء قائمته من الصفحة الأولى.
  Future<void> openCategory(HadithCategory category) async {
    _category = category;
    _items = const <HadithSummary>[];
    _page = 0;
    _lastPage = 1;
    _listStatus = ViewStatus.loading;
    notifyListeners();
    await loadMore();
  }

  Future<void> loadMore() async {
    final HadithCategory? category = _category;
    if (category == null || _loadingMore || !hasMore) {
      return;
    }

    _loadingMore = true;
    if (_page == 0) {
      _listStatus = ViewStatus.loading;
    }
    notifyListeners();

    try {
      final HadithPageResult result = await _repository.loadCategoryPage(
        categoryId: category.id,
        page: _page + 1,
      );
      _page = result.lastPage == 0 ? _page + 1 : result.lastPage < _page + 1
          ? result.lastPage
          : _page + 1;
      _lastPage = result.lastPage;
      _items = <HadithSummary>[..._items, ...result.items];
      _listStatus = ViewStatus.ready;
    } on Exception catch (error) {
      _errorMessage = readableNetworkError(error);
      _listStatus = ViewStatus.error;
    }

    _loadingMore = false;
    notifyListeners();
  }

  /// تصفير القسم المفتوح عند الرجوع للقائمة الرئيسية.
  void clearCategory() {
    _category = null;
    _items = const <HadithSummary>[];
    _page = 0;
    _lastPage = 1;
    _listStatus = ViewStatus.initial;
    notifyListeners();
  }

  Future<Hadith> loadHadith(int id) => _repository.loadHadith(id);
}
