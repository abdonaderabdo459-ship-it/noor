import 'package:flutter/material.dart';

/// أنماط النصوص المستخدمة في التطبيق.
abstract final class AppTextStyles {
  static const String uiFont = 'Almarai';
  static const String quranFont = 'ScheherazadeNew';

  /// خط العرض للعناوين: أميري (نسخي هادئ).
  static const String displayFont = 'Amiri';

  static const TextStyle displayLarge = TextStyle(
    fontFamily: uiFont,
    fontSize: 40,
    fontWeight: FontWeight.w700,
    height: 1.2,
  );

  /// عنوان الشاشة الرئيسي بخط العرض.
  static const TextStyle heading = TextStyle(
    fontFamily: displayFont,
    fontSize: 26,
    fontWeight: FontWeight.w400,
    height: 1.25,
  );

  /// اسم الصلاة في البطاقة الرئيسية.
  static const TextStyle heroTitle = TextStyle(
    fontFamily: displayFont,
    fontSize: 44,
    fontWeight: FontWeight.w400,
    height: 1.1,
  );

  /// عنوان قسم صغير بخط العرض.
  static const TextStyle sectionHeading = TextStyle(
    fontFamily: displayFont,
    fontSize: 20,
    fontWeight: FontWeight.w400,
    height: 1.2,
  );

  static const TextStyle titleLarge = TextStyle(
    fontFamily: uiFont,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.3,
  );

  static const TextStyle titleMedium = TextStyle(
    fontFamily: uiFont,
    fontSize: 17,
    fontWeight: FontWeight.w700,
    height: 1.35,
  );

  static const TextStyle body = TextStyle(
    fontFamily: uiFont,
    fontSize: 15,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static const TextStyle bodySecondary = TextStyle(
    fontFamily: uiFont,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.6,
  );

  static const TextStyle caption = TextStyle(
    fontFamily: uiFont,
    fontSize: 12.5,
    fontWeight: FontWeight.w500,
    height: 1.5,
  );

  static const TextStyle label = TextStyle(
    fontFamily: uiFont,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    letterSpacing: 0.2,
  );

  /// نص المصحف والأحاديث: خط نسخي واضح بحجم مريح للقراءة الطويلة.
  static const TextStyle quran = TextStyle(
    fontFamily: quranFont,
    fontSize: 26,
    fontWeight: FontWeight.w400,
    height: 1.9,
  );
}
