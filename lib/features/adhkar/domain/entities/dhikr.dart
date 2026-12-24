/// ذكر واحد مع عدد مرات تكراره.
class Dhikr {
  const Dhikr({required this.text, required this.repeatCount});

  final String text;
  final int repeatCount;
}

/// باب من أبواب الأذكار (أذكار الصباح، النوم، ...).
class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.title,
    required this.items,
  });

  final int id;
  final String title;
  final List<Dhikr> items;

  int get count => items.length;
}
