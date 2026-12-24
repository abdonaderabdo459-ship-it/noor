/// رسالة خطأ مفهومة بالعربية بدل نص الاستثناء التقني.
String readableNetworkError(Object error) {
  final String raw = error.toString();
  const List<String> networkSigns = <String>[
    'SocketException',
    'Failed host lookup',
    'TimeoutException',
    'ClientException',
    'Connection',
    'XMLHttpRequest',
  ];
  for (final String sign in networkSigns) {
    if (raw.contains(sign)) {
      return 'مفيش اتصال بالإنترنت. القسم ده محتاج الشبكة، وباقي التطبيق شغال من غيرها.';
    }
  }
  return 'حصلت مشكلة وإحنا بنجيب البيانات. جرّب تاني بعد شوية.';
}
