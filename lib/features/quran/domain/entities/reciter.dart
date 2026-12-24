/// قارئ مع روايته وسيرفر السور الخاص به.
class Reciter {
  const Reciter({
    required this.id,
    required this.name,
    required this.rewaya,
    required this.serverUrl,
    required this.surahCount,
  });

  final int id;
  final String name;
  final String rewaya;
  final String serverUrl;
  final int surahCount;

  /// رابط صوت سورة محددة داخل سيرفر القارئ.
  String audioUrlFor(int surahNumber) =>
      '$serverUrl${surahNumber.toString().padLeft(3, '0')}.mp3';

  /// معرّف فريد للقارئ مع روايته (القارئ قد يظهر بأكثر من رواية).
  String get key => '$id-$rewaya';
}
