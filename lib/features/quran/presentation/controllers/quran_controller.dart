import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:noor/core/constants/app_constants.dart';
import 'package:noor/core/storage/local_store.dart';
import 'package:noor/core/utils/error_text.dart';
import 'package:noor/features/quran/data/services/download_cancel_token.dart';
import 'package:noor/features/quran/domain/entities/downloaded_surah.dart';
import 'package:noor/features/quran/domain/entities/reciter.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';
import 'package:noor/features/quran/domain/repositories/quran_repository.dart';
import 'package:noor/features/prayer_times/presentation/controllers/prayer_times_controller.dart'
    show ViewStatus;

/// يدير قائمة السور والقرّاء والبحث والتنزيلات.
class QuranController extends ChangeNotifier {
  QuranController({
    required QuranRepository repository,
    required LocalStore localStore,
  })  : _repository = repository,
        _localStore = localStore;

  final QuranRepository _repository;
  final LocalStore _localStore;

  ViewStatus _status = ViewStatus.initial;
  List<Surah> _surahs = const <Surah>[];
  List<Reciter> _reciters = const <Reciter>[];
  Reciter? _selectedReciter;
  int? _lastSurahNumber;
  String _query = '';
  String? _errorMessage;
  int _downloadedBytes = 0;
  final Set<String> _downloadedKeys = <String>{};
  List<DownloadedSurah> _downloads = const <DownloadedSurah>[];
  final Map<String, DownloadCancelToken> _cancelTokens = <String, DownloadCancelToken>{};
  final Map<String, double> _downloadProgress = <String, double>{};

  ViewStatus get status => _status;
  List<Surah> get surahs => _surahs;
  List<Reciter> get reciters => _reciters;
  Reciter? get selectedReciter => _selectedReciter;

  /// آخر سورة استمع إليها، تبقى بعد إغلاق التطبيق.
  Surah? get lastSurah {
    final int? number = _lastSurahNumber;
    if (number == null) {
      return null;
    }
    for (final Surah surah in _surahs) {
      if (surah.number == number) {
        return surah;
      }
    }
    return null;
  }

  /// يحفظ آخر سورة لتظهر في اختصار «متابعة الاستماع».
  Future<void> rememberSurah(Surah surah) async {
    _lastSurahNumber = surah.number;
    notifyListeners();
    await _localStore.writeInt(AppConstants.keyLastSurahNumber, surah.number);
  }
  String get query => _query;
  String? get errorMessage => _errorMessage;
  int get downloadedBytes => _downloadedBytes;

  /// كل ما نُزّل من السور، أياً كان القارئ.
  List<DownloadedSurah> get downloads => _downloads;

  /// التنزيلات الجارية الآن.
  Set<String> get activeDownloadKeys => _cancelTokens.keys.toSet();

  /// تقدّم تنزيل جارٍ، من ٠ إلى ١.
  double progressFor(String key) => _downloadProgress[key] ?? 0;

  /// المفتاح الكامل لقارئ وسورة.
  String downloadKey(Reciter reciter, Surah surah) =>
      '${reciter.key}-${surah.number}';

  /// السور المطابقة لبحث المستخدم.
  List<Surah> get visibleSurahs {
    if (_query.trim().isEmpty) {
      return _surahs;
    }
    final String needle = _query.trim();
    return _surahs
        .where((Surah surah) =>
            surah.name.contains(needle) || '${surah.number}'.contains(needle))
        .toList(growable: false);
  }

  bool isDownloaded(Reciter reciter, Surah surah) =>
      _downloadedKeys.contains('${reciter.key}-${surah.number}');

  void search(String value) {
    _query = value;
    notifyListeners();
  }

  Future<void> load() async {
    _status = ViewStatus.loading;
    notifyListeners();

    try {
      _surahs = await _repository.loadSurahs();
      _reciters = await _loadReciters();
      _selectedReciter = _restoreReciter() ?? _reciters.firstOrNull;
      final int storedSurah =
          _localStore.readInt(AppConstants.keyLastSurahNumber);
      _lastSurahNumber = storedSurah > 0 ? storedSurah : null;
      _status = ViewStatus.ready;
      await _refreshDownloads();
    } on Exception catch (error) {
      _status = ViewStatus.error;
      _errorMessage = readableNetworkError(error);
    }

    notifyListeners();
  }

  /// قائمة القرّاء من الشبكة، ومع تعذّرها نستخدم قائمة مضمّنة داخل التطبيق.
  Future<List<Reciter>> _loadReciters() async {
    try {
      final List<Reciter> reciters = await _repository.loadReciters();
      if (reciters.isNotEmpty) {
        return reciters;
      }
    } on Exception catch (error) {
      debugPrint('قائمة القرّاء من الشبكة غير متاحة: $error');
    }
    final String raw = await rootBundle.loadString('assets/data/reciters.json');
    final List<dynamic> items = jsonDecode(raw) as List<dynamic>;
    return items.whereType<Map<String, dynamic>>().map((Map<String, dynamic> json) {
      return Reciter(
        id: (json['id'] as num?)?.toInt() ?? 0,
        name: (json['name'] ?? '').toString(),
        rewaya: (json['rewaya'] ?? '').toString(),
        serverUrl: (json['serverUrl'] ?? '').toString(),
        surahCount: (json['surahCount'] as num?)?.toInt() ?? 114,
      );
    }).toList(growable: false);
  }

  Reciter? _restoreReciter() {
    final int? id = int.tryParse(
      _localStore.readString(AppConstants.keyLastReciterId) ?? '',
    );
    if (id == null) {
      return null;
    }
    return _reciters.where((Reciter reciter) => reciter.id == id).firstOrNull;
  }

  Future<void> selectReciter(Reciter reciter) async {
    _selectedReciter = reciter;
    notifyListeners();
    await _localStore.writeString(AppConstants.keyLastReciterId, '${reciter.id}');
    await _refreshDownloads();
  }

  Future<void> downloadSurah(Surah surah, {void Function(double)? onProgress}) async {
    final Reciter? reciter = _selectedReciter;
    if (reciter == null) {
      return;
    }
    final String key = downloadKey(reciter, surah);
    final DownloadCancelToken token = DownloadCancelToken();
    _cancelTokens[key] = token;
    _downloadProgress[key] = 0;
    notifyListeners();
    try {
      await _repository.downloadSurah(
        reciter,
        surah.number,
        onProgress: (double value) {
          _downloadProgress[key] = value;
          onProgress?.call(value);
          notifyListeners();
        },
        cancelToken: token,
      );
    } on DownloadCancelledException {
      // ألغى المستخدم التنزيل: لا شيء يُحفظ ولا رسالة خطأ.
    } finally {
      _cancelTokens.remove(key);
      _downloadProgress.remove(key);
      await _refreshDownloads();
      notifyListeners();
    }
  }

  /// يلغي تنزيلًا جاريًا.
  void cancelDownload(String key) {
    _cancelTokens[key]?.cancel();
    notifyListeners();
  }

  /// يحذف كل السور المنزّلة.
  Future<void> deleteAllDownloads() async {
    await _repository.deleteAllDownloads();
    await _refreshDownloads();
    notifyListeners();
  }

  /// يحذف سورة منزّلة لقارئ معيّن.
  Future<void> deleteDownload(DownloadedSurah entry) async {
    final Reciter? reciter = _reciterByKey(entry.reciterKey);
    if (reciter == null) {
      return;
    }
    await _repository.deleteDownload(reciter, entry.surahNumber);
    await _refreshDownloads();
    notifyListeners();
  }

  Reciter? _reciterByKey(String key) {
    for (final Reciter reciter in _reciters) {
      if (reciter.key == key) {
        return reciter;
      }
    }
    return null;
  }

  /// اسم السورة من رقمها.
  String surahName(int number) {
    for (final Surah surah in _surahs) {
      if (surah.number == number) {
        return surah.name;
      }
    }
    return '$number';
  }

  /// اسم القارئ من مفتاحه.
  String reciterName(String key) => _reciterByKey(key)?.name ?? key;

  Future<void> deleteSurah(Surah surah) async {
    final Reciter? reciter = _selectedReciter;
    if (reciter == null) {
      return;
    }
    await _repository.deleteDownload(reciter, surah.number);
    await _refreshDownloads();
    notifyListeners();
  }

  Future<String?> localPathFor(Surah surah) async {
    final Reciter? reciter = _selectedReciter;
    if (reciter == null) {
      return null;
    }
    return _repository.localPathFor(reciter, surah.number);
  }

  Future<void> _refreshDownloads() async {
    _downloads = await _repository.downloads();
    // الإجمالي مجموع الملفات المعروضة نفسها، لا رقم منفصل قد يخالفها.
    _downloadedBytes = _downloads.fold<int>(
      0,
      (int sum, DownloadedSurah entry) => sum + entry.bytes,
    );
    _downloadedKeys.clear();
    final Reciter? reciter = _selectedReciter;
    if (reciter == null) {
      return;
    }
    for (final Surah surah in _surahs) {
      if (await _repository.isSurahDownloaded(reciter, surah.number)) {
        _downloadedKeys.add('${reciter.key}-${surah.number}');
      }
    }
  }
}
