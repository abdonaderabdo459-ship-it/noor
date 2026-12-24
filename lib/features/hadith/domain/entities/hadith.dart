/// قسم من أقسام مكتبة الأحاديث.
class HadithCategory {
  const HadithCategory({
    required this.id,
    required this.title,
    required this.count,
  });

  final int id;
  final String title;
  final int count;
}

/// حديث كامل مع درجته وشرحه.
class Hadith {
  const Hadith({
    required this.id,
    required this.title,
    required this.text,
    required this.grade,
    required this.attribution,
    required this.explanation,
    required this.reference,
  });

  final int id;
  final String title;
  final String text;
  final String grade;
  final String attribution;
  final String explanation;
  final String reference;
}

/// صفحة واحدة من نتائج قائمة الأحاديث.
class HadithPageResult {
  const HadithPageResult({
    required this.items,
    required this.lastPage,
    required this.totalItems,
  });

  final List<HadithSummary> items;
  final int lastPage;
  final int totalItems;
}

/// ملخّص حديث داخل القائمة.
class HadithSummary {
  const HadithSummary({required this.id, required this.title});

  final int id;
  final String title;
}
