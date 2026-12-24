import 'package:flutter/foundation.dart';
import 'package:noor/features/quran/data/datasources/quran_local_data_source.dart';
import 'package:noor/features/quran/data/datasources/quran_remote_data_source.dart';
import 'package:noor/features/quran/data/services/quran_storage_service.dart';
import 'package:noor/features/quran/data/services/download_cancel_token.dart';
import 'package:noor/features/quran/domain/entities/ayah.dart';
import 'package:noor/features/quran/domain/entities/downloaded_surah.dart';
import 'package:noor/features/quran/domain/entities/reciter.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';
import 'package:noor/features/quran/domain/repositories/quran_repository.dart';

class QuranRepositoryImpl implements QuranRepository {
  QuranRepositoryImpl({
    required QuranLocalDataSource localDataSource,
    required QuranRemoteDataSource remoteDataSource,
    required QuranStorageService storageService,
  })  : _localDataSource = localDataSource,
        _remoteDataSource = remoteDataSource,
        _storageService = storageService;

  final QuranLocalDataSource _localDataSource;
  final QuranRemoteDataSource _remoteDataSource;
  final QuranStorageService _storageService;

  final Map<int, List<Ayah>> _ayahCache = <int, List<Ayah>>{};

  @override
  Future<List<Surah>> loadSurahs() => _localDataSource.loadSurahs();

  @override
  Future<List<Reciter>> loadReciters() => _remoteDataSource.fetchReciters();

  @override
  Future<List<Ayah>> loadSurahAyahs(int surahNumber) async {
    final List<Ayah>? cached = _ayahCache[surahNumber];
    if (cached != null) {
      return cached;
    }
    final List<Ayah> ayahs = await _remoteDataSource.fetchSurahAyahs(surahNumber);
    _ayahCache[surahNumber] = ayahs;
    return ayahs;
  }

  @override
  Future<bool> isSurahDownloaded(Reciter reciter, int surahNumber) async =>
      await _storageService.existingPath(reciter.key, surahNumber) != null;

  @override
  Future<String> downloadSurah(
    Reciter reciter,
    int surahNumber, {
    void Function(double progress)? onProgress,
    DownloadCancelToken? cancelToken,
  }) {
    if (kIsWeb) {
      throw UnsupportedError('التنزيل متاح على أندرويد و iOS فقط.');
    }
    return _storageService.download(
      url: reciter.audioUrlFor(surahNumber),
      reciterKey: reciter.key,
      surahNumber: surahNumber,
      onProgress: onProgress,
      cancelToken: cancelToken,
    );
  }

  @override
  Future<String?> localPathFor(Reciter reciter, int surahNumber) =>
      _storageService.existingPath(reciter.key, surahNumber);

  @override
  Future<void> deleteDownload(Reciter reciter, int surahNumber) =>
      _storageService.delete(reciter.key, surahNumber);

  @override
  Future<int> downloadedBytes() => _storageService.totalBytes();

  @override
  Future<List<DownloadedSurah>> downloads() async {
    final List<({String reciterKey, int surahNumber, int bytes})> entries =
        await _storageService.listDownloads();
    return <DownloadedSurah>[
      for (final ({String reciterKey, int surahNumber, int bytes}) entry in entries)
        DownloadedSurah(
          reciterKey: entry.reciterKey,
          surahNumber: entry.surahNumber,
          bytes: entry.bytes,
        ),
    ];
  }

  @override
  Future<void> deleteAllDownloads() => _storageService.deleteAll();
}
