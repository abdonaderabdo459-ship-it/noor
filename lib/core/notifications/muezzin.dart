/// المؤذنون المتاحون: كل صوت ملف مرفق داخل التطبيق (res/raw)، فيعمل بدون إنترنت.
///
/// كل الملفات من ويكيميديا كومنز بترخيص يسمح بإعادة التوزيع، والمصدر مذكور
/// هنا وفي README. الملفات حُوّلت إلى MP3 بمعدل 96 كيلوبت (تحويل صيغة فقط).
enum Muezzin {
  adhan1(
    id: 'adhan_1',
    label: 'عاقب عزيز',
    license: 'CC0',
    source: 'commons.wikimedia.org/wiki/File:The_Adhan_-_Muslim_Call_to_Prayer_-_Aaqib_Azeez.mp3',
  ),
  adhan2(
    id: 'adhan_2',
    label: 'آدم سيناغدا',
    license: 'CC0',
    source: 'commons.wikimedia.org/wiki/File:Beautiful_adhan.ogg',
  ),
  adhan3(
    id: 'adhan_3',
    label: 'صباح فخري',
    license: 'ملكية عامة',
    source: 'commons.wikimedia.org/wiki/File:Call_to_prayer_by_Sabah_Fakhry.mp3',
  ),
  adhan4(
    id: 'adhan_4',
    label: 'المسجد النبوي',
    license: 'CC BY 3.0 · ejaz215',
    source: 'commons.wikimedia.org/wiki/File:33937_ejaz215_call-to-prayer-from-the-prophet-s-mo.ogg',
  );

  const Muezzin({
    required this.id,
    required this.label,
    required this.license,
    required this.source,
  });

  /// معرّف الملف في `res/raw`، ويُستخدم أيضًا في معرّف قناة الإشعار.
  final String id;
  final String label;
  final String license;
  final String source;

  static Muezzin fromId(String? id) => Muezzin.values.firstWhere(
        (Muezzin item) => item.id == id,
        orElse: () => Muezzin.adhan1,
      );
}
