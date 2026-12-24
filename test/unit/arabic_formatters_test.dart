import 'package:flutter_test/flutter_test.dart';
import 'package:noor/core/utils/arabic_formatters.dart';

void main() {
  group('ArabicFormatters', () {
    test('يعرض الوقت بصيغة 12 ساعة بدون لاحقة', () {
      expect(ArabicFormatters.clock(DateTime(2026, 12, 15, 5, 11)), '٠٥:١١');
      expect(ArabicFormatters.clock(DateTime(2026, 12, 15, 13, 5)), '٠١:٠٥');
      expect(ArabicFormatters.clock(DateTime(2026, 12, 15, 0, 30)), '١٢:٣٠');
    });

    test('لاحقة الوقت صباحًا ومساءً', () {
      expect(ArabicFormatters.period(DateTime(2026, 12, 15, 5, 11)), 'ص');
      expect(ArabicFormatters.period(DateTime(2026, 12, 15, 18, 20)), 'م');
    });

    test('العدّاد التنازلي لا يصبح سالبًا', () {
      expect(
        ArabicFormatters.countdown(const Duration(hours: 1, minutes: 2, seconds: 3)),
        '٠١:٠٢:٠٣',
      );
      expect(ArabicFormatters.countdown(const Duration(seconds: -5)), '٠٠:٠٠:٠٠');
    });

    test('الأرقام عربية-هندية', () {
      expect(ArabicFormatters.number(17), '١٧');
      expect(ArabicFormatters.number(2026), '٢٠٢٦');
    });

    test('مدة التسجيل بالكلمات', () {
      expect(ArabicFormatters.elapsedWords(Duration.zero), '٠ ثانية');
      expect(
        ArabicFormatters.elapsedWords(const Duration(seconds: 12)),
        '١٢ ثانية',
      );
      expect(
        ArabicFormatters.elapsedWords(const Duration(minutes: 1, seconds: 5)),
        '١ دقيقة و٥ ثانية',
      );
      expect(
        ArabicFormatters.elapsedWords(const Duration(minutes: 2)),
        '٢ دقيقة',
      );
    });

    test('مدة الصوت بصيغة د:ث', () {
      expect(
        ArabicFormatters.playbackDuration(const Duration(minutes: 5, seconds: 4)),
        '٥:٠٤',
      );
    });
  });
}
