import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:noor/features/quran/data/services/download_cancel_token.dart';

/// يحفظ ملفات السور داخل مساحة التطبيق الخاصة (غير ظاهرة في مدير الملفات).
class QuranStorageService {
  QuranStorageService({http.Client? httpClient})
      : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;

  Future<Directory> _quranDirectory() async {
    final Directory base = await getApplicationSupportDirectory();
    final Directory directory = Directory('${base.path}/quran_audio');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<String> _filePath(String reciterKey, int surahNumber) async {
    final Directory directory = await _quranDirectory();
    return '${directory.path}/$reciterKey-${surahNumber.toString().padLeft(3, '0')}.mp3';
  }

  Future<String?> existingPath(String reciterKey, int surahNumber) async {
    if (kIsWeb) {
      return null;
    }
    final String path = await _filePath(reciterKey, surahNumber);
    return await File(path).exists() ? path : null;
  }

  Future<String> download({
    required String url,
    required String reciterKey,
    required int surahNumber,
    void Function(double progress)? onProgress,
    DownloadCancelToken? cancelToken,
  }) async {
    final String path = await _filePath(reciterKey, surahNumber);
    final http.Request request = http.Request('GET', Uri.parse(url));
    final http.StreamedResponse response =
        await _httpClient.send(request);

    if (response.statusCode != 200) {
      throw Exception('تعذّر تنزيل السورة (${response.statusCode}).');
    }

    final int total = response.contentLength ?? 0;
    final File file = File('$path.part');
    final IOSink sink = file.openWrite();
    int received = 0;

    await for (final List<int> chunk in response.stream) {
      if (cancelToken?.isCancelled ?? false) {
        await sink.close();
        if (await file.exists()) {
          await file.delete();
        }
        throw const DownloadCancelledException();
      }
      sink.add(chunk);
      received += chunk.length;
      if (total > 0) {
        onProgress?.call((received / total).clamp(0, 1));
      }
    }
    await sink.flush();
    await sink.close();

    return (await file.rename(path)).path;
  }

  Future<void> delete(String reciterKey, int surahNumber) async {
    if (kIsWeb) {
      return;
    }
    final File file = File(await _filePath(reciterKey, surahNumber));
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// كل الملفات المنزّلة: القارئ ورقم السورة وحجم الملف.
  Future<List<({String reciterKey, int surahNumber, int bytes})>> listDownloads() async {
    if (kIsWeb) {
      return <({String reciterKey, int surahNumber, int bytes})>[];
    }
    final Directory directory = await _quranDirectory();
    final List<({String reciterKey, int surahNumber, int bytes})> entries =
        <({String reciterKey, int surahNumber, int bytes})>[];
    await for (final FileSystemEntity entity in directory.list()) {
      if (entity is! File || !entity.path.endsWith('.mp3')) {
        continue;
      }
      final String name = entity.path.split('/').last.replaceAll('.mp3', '');
      final int splitAt = name.lastIndexOf('-');
      if (splitAt <= 0) {
        continue;
      }
      final int? surahNumber = int.tryParse(name.substring(splitAt + 1));
      if (surahNumber == null) {
        continue;
      }
      entries.add((
        reciterKey: name.substring(0, splitAt),
        surahNumber: surahNumber,
        bytes: await entity.length(),
      ));
    }
    entries.sort((a, b) {
      final int byReciter = a.reciterKey.compareTo(b.reciterKey);
      return byReciter != 0 ? byReciter : a.surahNumber.compareTo(b.surahNumber);
    });
    return entries;
  }

  /// يحذف كل الملفات المنزّلة.
  Future<void> deleteAll() async {
    if (kIsWeb) {
      return;
    }
    final Directory directory = await _quranDirectory();
    await for (final FileSystemEntity entity in directory.list()) {
      if (entity is File) {
        await entity.delete();
      }
    }
  }

  Future<int> totalBytes() async {
    if (kIsWeb) {
      return 0;
    }
    final Directory directory = await _quranDirectory();
    int total = 0;
    await for (final FileSystemEntity entity in directory.list()) {
      if (entity is File) {
        total += await entity.length();
      }
    }
    return total;
  }
}
