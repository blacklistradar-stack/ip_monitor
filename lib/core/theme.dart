import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // 👈 استدعاء الحزمة

class AppTheme {
  static ThemeData get darkTheme {
    return ThemeData.dark().copyWith(
      // تحديد اللون الأساسي والخلفيات الخاصة بك هنا...
      scaffoldBackgroundColor: const Color(0xFF0D1B2A),
      cardColor: const Color(0xFF1B263B),

      // ✅ تطبيق خط Cairo الأنيق على جميع النصوص في التطبيق تلقائياً
      textTheme: GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme),

      colorScheme: const ColorScheme.dark(
        primary: Color(0xFF415A77),
        secondary: Color(0xFF778DA9),
        error: Colors.redAccent,
      ),
    );
  }
}
