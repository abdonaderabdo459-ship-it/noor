/// سورة من المصحف.
class Surah {
  const Surah({
    required this.number,
    required this.name,
    required this.ayahCount,
    required this.revelationType,
  });

  final int number;
  final String name;
  final int ayahCount;
  final String revelationType;

  bool get isMeccan => revelationType.toLowerCase() == 'meccan';

  String get revelationLabel => isMeccan ? 'مكية' : 'مدنية';
}
