import 'package:flutter/material.dart';

/// نص رقمي (وقت، عدّاد، حجم ملف) يُبنى دائمًا من اليسار لليمين،
/// مع لاحقة عربية اختيارية (ص/م) تُعرض بعده مباشرة.
/// هذا يمنع اتجاه الواجهة من عكس ترتيب الأرقام أو خلط لاحقة الوقت.
class NumericText extends StatelessWidget {
  const NumericText(
    this.value, {
    this.suffix,
    this.style,
    this.suffixStyle,
    this.textAlign = TextAlign.left,
    super.key,
  });

  final String value;
  final String? suffix;
  final TextStyle? style;
  final TextStyle? suffixStyle;
  final TextAlign textAlign;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(value, style: style, textAlign: textAlign),
          if (suffix != null && suffix!.isNotEmpty)
            Text(' $suffix', style: suffixStyle ?? style),
        ],
      ),
    );
  }
}
