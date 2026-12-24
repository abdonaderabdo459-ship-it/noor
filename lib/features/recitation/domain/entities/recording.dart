import 'package:flutter/foundation.dart';

/// تسجيل تلاوة محفوظ داخل مساحة التطبيق.
@immutable
class Recording {
  const Recording({
    required this.path,
    required this.createdAt,
    required this.bytes,
  });

  final String path;
  final DateTime createdAt;
  final int bytes;
}
