import 'package:flutter/foundation.dart';

/// سورة منزّلة داخل مساحة التطبيق.
@immutable
class DownloadedSurah {
  const DownloadedSurah({
    required this.reciterKey,
    required this.surahNumber,
    required this.bytes,
  });

  final String reciterKey;
  final int surahNumber;
  final int bytes;

  String get key => '$reciterKey-$surahNumber';
}
