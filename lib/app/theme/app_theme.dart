import 'package:flutter/material.dart';
import 'package:noor/app/theme/app_colors.dart';
import 'package:noor/app/theme/app_palette.dart';
import 'package:noor/app/theme/app_text_styles.dart';

/// ثيم التطبيق الموحّد (Material 3) مبنيًا من اللوحة المختارة.
abstract final class AppTheme {
  static ThemeData of(AppPalette palette) {
    // ربط الألوان المختصرة باللوحة الفعّالة قبل بناء أي واجهة.
    AppColors.bind(palette);

    final ColorScheme scheme = ColorScheme(
      brightness: palette.isDark ? Brightness.dark : Brightness.light,
      primary: palette.accent,
      onPrimary: palette.onAccent,
      secondary: palette.accent,
      onSecondary: palette.onAccent,
      surface: palette.panel,
      onSurface: palette.textPrimary,
      error: AppColors.danger,
      onError: palette.onAccent,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: palette.isDark ? Brightness.dark : Brightness.light,
      colorScheme: scheme,
      scaffoldBackgroundColor: palette.ground,
      canvasColor: palette.ground,
      fontFamily: AppTextStyles.uiFont,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.transparent,
      extensions: <ThemeExtension<dynamic>>[palette],
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: AppTextStyles.titleMedium.copyWith(
          color: palette.textPrimary,
        ),
        iconTheme: IconThemeData(color: palette.textPrimary),
      ),
      textTheme: TextTheme(
        displayLarge: AppTextStyles.heroTitle.copyWith(color: palette.textPrimary),
        titleLarge: AppTextStyles.heading.copyWith(color: palette.textPrimary),
        titleMedium: AppTextStyles.titleMedium.copyWith(
          color: palette.textPrimary,
        ),
        bodyLarge: AppTextStyles.body.copyWith(color: palette.textPrimary),
        bodyMedium: AppTextStyles.bodySecondary.copyWith(
          color: palette.textSecondary,
        ),
        bodySmall: AppTextStyles.caption.copyWith(color: palette.textSecondary),
        labelLarge: AppTextStyles.label.copyWith(color: palette.accent),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: palette.ground,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: 66,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle>(
          (Set<WidgetState> states) => TextStyle(
            fontFamily: AppTextStyles.uiFont,
            fontSize: 11,
            fontWeight: states.contains(WidgetState.selected)
                ? FontWeight.w700
                : FontWeight.w400,
            color: states.contains(WidgetState.selected)
                ? palette.accent
                : palette.textSecondary,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData>(
          (Set<WidgetState> states) => IconThemeData(
            size: 23,
            color: states.contains(WidgetState.selected)
                ? palette.accent
                : palette.textSecondary,
          ),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: palette.hairline,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.panel,
        contentTextStyle: AppTextStyles.body.copyWith(
          color: palette.textPrimary,
        ),
        behavior: SnackBarBehavior.floating,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: palette.accent,
        inactiveTrackColor: palette.hairline,
        thumbColor: palette.accent,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? palette.onAccent
              : palette.textSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? palette.accent
              : palette.hairline,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color>(
          (Set<WidgetState> states) => states.contains(WidgetState.selected)
              ? palette.accent
              : palette.hairline,
        ),
      ),
    );
  }

  /// الوضع الداكن الافتراضي (فحمي، ذهبي).
  static ThemeData get dark => of(AppPalette.dark());
}
