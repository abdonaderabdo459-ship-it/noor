import 'package:noor/features/quran/data/services/download_cancel_token.dart';
import 'package:noor/features/quran/domain/entities/ayah.dart';
import 'package:noor/features/quran/domain/entities/downloaded_surah.dart';
import 'package:noor/features/quran/domain/entities/reciter.dart';
import 'package:noor/features/quran/domain/entities/surah.dart';

/// عقد الوصول لبيانات المصحف: السور، القرّاء، النص، والملفات المنزّلة.
abstract interface class QuranRepository {
  Future<List<Surah>> loadSurahs();

  Future<List<Reciter>> loadReciters();

  Future<List<Ayah>> loadSurahAyahs(int surahNumber);

  Future<bool> isSurahDownloaded(Reciter reciter, int surahNumber);

  /// ينزّل السورة داخل مساحة التطبيق الخاصة ويعيد مسارها.
  Future<String> downloadSurah(
    Reciter reciter,
    int surahNumber, {
    void Function(double progress)? onProgress,
    DownloadCancelToken? cancelToken,
  });

  Future<String?> localPathFor(Reciter reciter, int surahNumber);

  Future<void> deleteDownload(Reciter reciter, int surahNumber);

  Future<int> downloadedBytes();

  /// كل ما نُزّل، لعرضه وحذفه من شاشة التنزيلات.
  Future<List<DownloadedSurah>> downloads();

  Future<void> deleteAllDownloads();
}
