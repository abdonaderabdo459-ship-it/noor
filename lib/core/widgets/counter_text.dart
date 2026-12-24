import 'package:flutter/material.dart';
import 'package:noor/core/utils/arabic_formatters.dart';

/// عدّاد بصيغة «المنجَز / الهدف» (مثال: ٠ / ١٠).
///
/// الرقمان لا يُجمعان في سلسلة واحدة: الفاصل بين رقمين عربيين-هنديين يفصل
/// المقطعين عند خوارزمية الاتجاهين فيُعاد ترتيبهما (٠ / ١٠ تصبح ١٠ / ٠).
/// لذلك يُبنى العدّاد من ثلاثة عناصر منفصلة داخل اتجاه ثابت من اليسار لليمين،
/// فيبقى الترتيب هو ترتيب العناصر نفسه مهما كان سياق الصفحة.
class CounterText extends StatelessWidget {
  const CounterText({
    required this.done,
    required this.target,
    this.style,
    super.key,
  });

  final int done;
  final int target;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(ArabicFormatters.number(done), style: style),
          Text(' / ', style: style),
          Text(ArabicFormatters.number(target), style: style),
        ],
      ),
    );
  }
}
