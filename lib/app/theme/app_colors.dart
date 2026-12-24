import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_palette.dart';

/// أسماء ألوان مختصرة تُقرأ من اللوحة الفعّالة.
///
/// الثيم يربط اللوحة هنا مرة واحدة عند كل بناء (`bind`)، فكل الشاشات
/// تتبع لون التمييز والوضع الداكن/الفاتح و AMOLED بدون تمرير اللوحة يدويًا.
abstract final class AppColors {
  static AppPalette _palette = AppPalette.dark();

  static AppPalette get palette => _palette;

  static void bind(AppPalette palette) => _palette = palette;

  static Color get background => _palette.ground;
  static Color get backgroundElevated => _palette.panel;
  static Color get surface => _palette.panel;
  static Color get surfaceSoft => _palette.panel;

  static Color get primary => _palette.accent;
  static Color get primaryDeep => _palette.accent;
  static Color get secondary => _palette.accent;
  static Color get accent => _palette.accent;

  static Color get textPrimary => _palette.textPrimary;
  static Color get textSecondary => _palette.textSecondary;
  static Color get textMuted => _palette.textSecondary;

  static Color get border => _palette.hairline;

  /// أخضر هادئ للدرجات الصحيحة، وأحمر هادئ للأخطاء.
  static Color get success =>
      _palette.isDark ? const Color(0xFF7E9C7F) : const Color(0xFF4C6B4E);
  static Color get danger =>
      _palette.isDark ? const Color(0xFFC98A82) : const Color(0xFF9A5A52);
}
