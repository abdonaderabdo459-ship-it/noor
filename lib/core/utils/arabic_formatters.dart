/// أدوات تنسيق النصوص العربية: الأرقام وأسماء الأيام والساعات.
///
/// الأرقام تُعرض عربية-هندية (٠١٢٣). ولأن خوارزمية الاتجاهين تفصل الرقم عند
/// النقطتين (:) وتعيد ترتيب المقاطع في سياق عربي، تُعرض كل الأرقام المركّبة
/// داخل `NumericText` الذي يثبّت اتجاهها من اليسار لليمين.
abstract final class ArabicFormatters {
  static const List<String> _weekdays = <String>[
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];

  static const List<String> _gregorianMonths = <String>[
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  static const List<String> _arabicDigits = <String>[
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];

  /// تنسيق رقم للعرض بالأرقام العربية-الهندية.
  static String number(Object value) {
    final StringBuffer buffer = StringBuffer();
    for (final int rune in value.toString().runes) {
      final int digit = rune - 0x30;
      buffer.write(
        digit >= 0 && digit <= 9 ? _arabicDigits[digit] : String.fromCharCode(rune),
      );
    }
    return buffer.toString();
  }

  static String weekday(DateTime date) => _weekdays[date.weekday - 1];

  static String gregorianDate(DateTime date) =>
      '${number(date.day)} ${_gregorianMonths[date.month - 1]} ${number(date.year)}';

  /// الوقت بصيغة 12 ساعة بدون لاحقة ص/م (اللاحقة تُعرض منفصلة).
  /// الساعة تُكتب بخانتين (٠٥:١١) لأن الرقم ٥ العربي-الهندي يشبه الصفر
  /// في القراءة السريعة، فتوحيد الخانات يمنع اللبس.
  static String clock(DateTime time) {
    final int hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    return '${number(hour.toString().padLeft(2, '0'))}:'
        '${number(time.minute.toString().padLeft(2, '0'))}';
  }

  /// لاحقة الوقت: صباحًا أو مساءً.
  static String period(DateTime time) => time.hour < 12 ? 'ص' : 'م';

  /// عدّاد تنازلي بصيغة س:د:ث.
  static String countdown(Duration duration) {
    final Duration safe = duration.isNegative ? Duration.zero : duration;
    final String hours = number(safe.inHours.toString().padLeft(2, '0'));
    final String minutes = number((safe.inMinutes % 60).toString().padLeft(2, '0'));
    final String seconds = number((safe.inSeconds % 60).toString().padLeft(2, '0'));
    return '$hours:$minutes:$seconds';
  }

  /// مدة صوتية بصيغة د:ث.
  static String playbackDuration(Duration duration) {
    final Duration safe = duration.isNegative ? Duration.zero : duration;
    final String minutes = number(safe.inMinutes.toString());
    final String seconds = number((safe.inSeconds % 60).toString().padLeft(2, '0'));
    return '$minutes:$seconds';
  }

  /// مدة بالكلمات: «١٢ ثانية»، «دقيقة و٥ ثانية»، بلا أصفار على هيئة نقاط.
  static String elapsedWords(Duration elapsed) {
    final int seconds = elapsed.isNegative ? 0 : elapsed.inSeconds;
    if (seconds < 60) {
      return '${number(seconds)} ثانية';
    }
    final int minutes = seconds ~/ 60;
    final int rest = seconds % 60;
    if (rest == 0) {
      return '${number(minutes)} دقيقة';
    }
    return '${number(minutes)} دقيقة و${number(rest)} ثانية';
  }

  /// حجم ملف مقروء.
  static String fileSize(int bytes) {
    if (bytes < 1024) {
      return '${number(bytes)} بايت';
    }
    if (bytes < 1024 * 1024) {
      return '${number((bytes / 1024).toStringAsFixed(0))} ك.ب';
    }
    return '${number((bytes / (1024 * 1024)).toStringAsFixed(1))} م.ب';
  }
}
