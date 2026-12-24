import 'dart:io';

import 'package:noor/features/recitation/domain/entities/recording.dart';
import 'package:path_provider/path_provider.dart';

/// يخزّن تسجيلات التلاوة داخل مساحة التطبيق الخاصة، بلا صلاحية تخزين خارجية.
class RecitationStorageService {
  const RecitationStorageService();

  Future<Directory> _directory() async {
    final Directory base = await getApplicationSupportDirectory();
    final Directory dir = Directory('${base.path}/recitations');
    if (!dir.existsSync()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  /// مسار جديد لتسجيل، بامتداد m4a (AAC).
  Future<String> newRecordingPath() async {
    final Directory dir = await _directory();
    final int stamp = DateTime.now().millisecondsSinceEpoch;
    return '${dir.path}/recitation-$stamp.m4a';
  }

  Future<List<Recording>> list() async {
    final Directory dir = await _directory();
    final List<FileSystemEntity> entries = dir.listSync();
    final List<Recording> items = <Recording>[];
    for (final FileSystemEntity entry in entries) {
      if (entry is! File || !entry.path.endsWith('.m4a')) {
        continue;
      }
      final FileStat stat = entry.statSync();
      items.add(
        Recording(
          path: entry.path,
          createdAt: stat.modified,
          bytes: stat.size,
        ),
      );
    }
    items.sort((Recording a, Recording b) => b.createdAt.compareTo(a.createdAt));
    return items;
  }

  Future<void> delete(Recording recording) async {
    final File file = File(recording.path);
    if (file.existsSync()) {
      await file.delete();
    }
  }
}
