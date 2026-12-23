import 'package:flutter/material.dart';

/// ألوان التصميم الرمادي/المودرن (Soft UI) المعتمد لتصميم تطبيق الموظفين —
/// نفس الألوان المستخدمة في تصميم الشاشات (Main.dc.html وباقي الشاشات).
class AppColors {
  static const primary = Color(0xFF23262F); // أنثراسايت غامق — اللون الأساسي للأزرار والعناصر النشطة
  static const ink = Color(0xFF1F2430); // لون النص الأساسي
  static const muted = Color(0xFF6B7280); // نص ثانوي/وصفي
  static const chipBg = Color(0xFFEEF0F3); // خلفية شرائح الدور/الأيقونات الرمادية
  static const chipText = Color(0xFF3F4654); // نص شرائح الدور
  static const surface = Color(0xFFF3F4F6); // خلفية الشاشة
  static const border = Color(0xFFE5E7EB);

  // ألوان الحالة الدلالية (منفصلة عن لون الهوية، زي ما اتفقنا في التصميم)
  static const danger = Color(0xFFC23A3A);
  static const dangerBg = Color(0xFFFBEAEA);
  static const warning = Color(0xFFA3720E);
  static const warningBg = Color(0xFFFBF0DB);
  static const success = Color(0xFF1F8A4C);
  static const successBg = Color(0xFFE4F5EB);

  static const textMuted = muted; // اسم قديم مستخدم في أماكن تانية بالكود — نفس اللون
}

class AppTheme {
  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      colorSchemeSeed: AppColors.primary,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.surface,
      fontFamily: 'Cairo',
    );

    return base.copyWith(
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: true,
        surfaceTintColor: Colors.transparent,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: Colors.white,
        shadowColor: Colors.black.withOpacity(0.06),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size.fromHeight(50),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}

/// ظل ناعم موحّد لاستخدامه في أي Container بديل عن Card (نفس ظل التصميم المعتمد).
List<BoxShadow> softShadow({double opacity = 0.05, double blur = 18, Offset offset = const Offset(0, 6)}) => [
      BoxShadow(color: Colors.black.withOpacity(opacity), blurRadius: blur, offset: offset),
    ];
