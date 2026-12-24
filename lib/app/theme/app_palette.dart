import 'package:flutter/material.dart';

/// لون التمييز: أربع لوحات هادئة منخفضة التشبّع.
enum AppAccent { gold, emerald, teal, silver }

extension AppAccentInfo on AppAccent {
  String get label => switch (this) {
    AppAccent.gold => 'ذهبي',
    AppAccent.emerald => 'زمرد',
    AppAccent.teal => 'أزرق مخضر',
    AppAccent.silver => 'رمادي فضي',
  };

  /// اللون على الخلفية الداكنة.
  Color get onDark => switch (this) {
    AppAccent.gold => Color(0xFFC3A25F),
    AppAccent.emerald => Color(0xFF7F9C80),
    AppAccent.teal => Color(0xFF5F8C8A),
    AppAccent.silver => Color(0xFFA9AFB3),
  };

  /// نفس اللون على الخلفية الفاتحة، أغمق قليلًا ليبقى مقروءًا.
  Color get onLight => switch (this) {
    AppAccent.gold => Color(0xFF8A6A2C),
    AppAccent.emerald => Color(0xFF47694C),
    AppAccent.teal => Color(0xFF35605F),
    AppAccent.silver => Color(0xFF5F666B),
  };

  static AppAccent fromId(String? id) => AppAccent.values.firstWhere(
    (AppAccent item) => item.name == id,
    orElse: () => AppAccent.gold,
  );
}

/// لوحة ألوان الواجهة: أرضية فحمية دافئة أو كريمية، لون تمييز واحد،
/// ورمادي واحد للنصوص الثانوية. بلا تدرجات ولا هالات.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.ground,
    required this.panel,
    required this.hairline,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.onAccent,
    required this.isDark,
    required this.accentChoice,
    required this.amoled,
  });

  final Color ground;
  final Color panel;
  final Color hairline;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color onAccent;
  final bool isDark;
  final AppAccent accentChoice;
  final bool amoled;

  /// الوضع الداكن: فحمي دافئ، أو أسود نقي على شاشات AMOLED.
  factory AppPalette.dark({
    AppAccent accent = AppAccent.gold,
    bool amoled = false,
  }) {
    return AppPalette(
      ground: amoled ? const Color(0xFF000000) : const Color(0xFF15120E),
      panel: amoled ? const Color(0xFF0A0908) : const Color(0xFF1C1813),
      hairline: amoled ? const Color(0xFF1F1C18) : const Color(0xFF2C2620),
      textPrimary: const Color(0xFFF0EAE0),
      textSecondary: const Color(0xFF958C80),
      accent: accent.onDark,
      onAccent: const Color(0xFF15120E),
      isDark: true,
      accentChoice: accent,
      amoled: amoled,
    );
  }

  /// الوضع الفاتح: كريمي هادئ بنفس لوحة التمييز.
  factory AppPalette.light({AppAccent accent = AppAccent.gold}) {
    return AppPalette(
      ground: const Color(0xFFF4F0E8),
      panel: const Color(0xFFFCFAF5),
      hairline: const Color(0xFFE0D9CC),
      textPrimary: const Color(0xFF1E1A15),
      textSecondary: const Color(0xFF6E675D),
      accent: accent.onLight,
      onAccent: const Color(0xFFFCFAF5),
      isDark: false,
      accentChoice: accent,
      amoled: false,
    );
  }

  static AppPalette of(BuildContext context) =>
      Theme.of(context).extension<AppPalette>() ??
      AppPalette.dark(accent: AppAccent.gold);

  @override
  AppPalette copyWith({
    Color? ground,
    Color? panel,
    Color? hairline,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? onAccent,
    bool? isDark,
    AppAccent? accentChoice,
    bool? amoled,
  }) {
    return AppPalette(
      ground: ground ?? this.ground,
      panel: panel ?? this.panel,
      hairline: hairline ?? this.hairline,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      isDark: isDark ?? this.isDark,
      accentChoice: accentChoice ?? this.accentChoice,
      amoled: amoled ?? this.amoled,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) {
      return this;
    }
    return AppPalette(
      ground: Color.lerp(ground, other.ground, t)!,
      panel: Color.lerp(panel, other.panel, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
      accentChoice: t < 0.5 ? accentChoice : other.accentChoice,
      amoled: t < 0.5 ? amoled : other.amoled,
    );
  }
}
