import 'package:noor/core/utils/umm_al_qura_table.dart';

/// تحويل التاريخ الميلادي إلى هجري على الجهاز بتقويم أم القرى.
class HijriDate {
  const HijriDate({required this.day, required this.month, required this.year});

  final int day;
  final int month;
  final int year;

  static const List<String> monthNames = <String>[
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الآخر',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  /// من جدول أم القرى؛ وإن خرج التاريخ عن مداه، حسابٌ تقريبي.
  factory HijriDate.fromGregorian(DateTime date) {
    final HijriDate? fromTable = _fromUmmAlQura(date);
    if (fromTable != null) {
      return fromTable;
    }
    return HijriDate._arithmetic(date);
  }

  /// اليوم اليولياني لرقم ميلادي.
  static int julianDayNumber(DateTime date) {
    final int a = (14 - date.month) ~/ 12;
    final int y = date.year + 4800 - a;
    final int m = date.month + 12 * a - 3;
    return date.day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045;
  }

  static HijriDate? _fromUmmAlQura(DateTime date) {
    final int mcjdn = julianDayNumber(date) - 2400000;
    final List<int> starts = kUmmAlQuraMonthStarts;
    if (mcjdn < starts.first || mcjdn >= starts.last) {
      return null;
    }
    int low = 0;
    int high = starts.length - 1;
    while (low < high) {
      final int mid = (low + high + 1) ~/ 2;
      if (starts[mid] <= mcjdn) {
        low = mid;
      } else {
        high = mid - 1;
      }
    }
    return HijriDate(
      day: mcjdn - starts[low] + 1,
      month: low % 12 + 1,
      year: kUmmAlQuraFirstYear + low ~/ 12,
    );
  }

  /// حساب تقريبي حين يخرج التاريخ عن مدى الجدول.
  factory HijriDate._arithmetic(DateTime date) {
    final int day = date.day;
    final int month = date.month;
    final int year = date.year;

    int julianDay;
    if (year > 1582 || (year == 1582 && (month > 10 || (month == 10 && day >= 15)))) {
      julianDay = ((1461 * (year + 4800 + ((month - 14) ~/ 12))) ~/ 4) +
          ((367 * (month - 2 - 12 * (((month - 14) ~/ 12)))) ~/ 12) -
          ((3 * (((year + 4900 + ((month - 14) ~/ 12)) ~/ 100))) ~/ 4) +
          day -
          32075;
    } else {
      julianDay = 367 * year -
          ((7 * (year + 5001 + ((month - 9) ~/ 7))) ~/ 4) +
          ((275 * month) ~/ 9) +
          day +
          1729777;
    }

    final int l = julianDay - 1948440 + 10632;
    final int n = ((l - 1) ~/ 10631);
    int remainder = l - 10631 * n + 354;
    final int j = ((10985 - remainder) ~/ 5316) * ((50 * remainder) ~/ 17719) +
        (remainder ~/ 5670) * ((43 * remainder) ~/ 15238);
    remainder = remainder -
        ((30 - j) ~/ 15) * ((17719 * j) ~/ 50) -
        (j ~/ 16) * ((15238 * j) ~/ 43) +
        29;
    final int hijriMonth = (24 * remainder) ~/ 709;
    final int hijriDay = remainder - ((709 * hijriMonth) ~/ 24);
    final int hijriYear = 30 * n + j - 30;

    return HijriDate(day: hijriDay, month: hijriMonth, year: hijriYear);
  }

  String get monthName => monthNames[(month - 1).clamp(0, 11)];
}
