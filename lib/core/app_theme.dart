import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color olive = Color(0xFF7E9655);
  static const Color oliveDark = Color(0xFF5F7740);
  static const Color roosterRed = Color(0xFFD95645);
  static const Color cream = Color(0xFFF7F4EA);
  static const Color charcoal = Color(0xFF0E0E0E);

  static ThemeData light() {
    final base = ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: olive,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: cream,
      useMaterial3: true,
    );
    return base.copyWith(
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
      appBarTheme: const AppBarTheme(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: charcoal,
      ),
      cardTheme: const CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
    );
  }
}
