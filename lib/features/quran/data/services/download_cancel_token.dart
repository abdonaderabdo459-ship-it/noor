/// إشارة إلغاء لتنزيل جارٍ.
class DownloadCancelToken {
  bool _cancelled = false;

  bool get isCancelled => _cancelled;

  void cancel() => _cancelled = true;
}

/// يُرمى عند إلغاء المستخدم للتنزيل.
class DownloadCancelledException implements Exception {
  const DownloadCancelledException();

  @override
  String toString() => 'أُلغي التنزيل.';
}
