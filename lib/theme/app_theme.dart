import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primary       = Color(0xFF0A84FF);
  static const Color primaryDark   = Color(0xFF003D7A);
  static const Color primaryDeep   = Color(0xFF030912);
  static const Color accent        = Color(0xFF00D4FF);
  static const Color background    = Color(0xFF030912);
  static const Color surface       = Color(0xFF060F1A);
  static const Color surfaceCard   = Color(0xFF060F1A);
  static const Color textPrimary   = Color(0xFFE8F4FF);
  static const Color textSecondary = Color(0xFF7BA7CC);
  static const Color border        = Color(0xFF0D2137);
  static const Color danger        = Color(0xFFFF3B5C);
  static const Color warning       = Color(0xFFFFAB00);
  static const Color success       = Color(0xFF00E5A0);
  static const Color info          = Color(0xFF00D4FF);
  static const Color textDark      = Color(0xFFE8F4FF);

  static ThemeData get theme => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: primary, primary: primary, brightness: Brightness.dark,
    ),
    scaffoldBackgroundColor: background,
    textTheme: GoogleFonts.montserratTextTheme(ThemeData.dark().textTheme),
    useMaterial3: true,
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      foregroundColor: textPrimary,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: GoogleFonts.montserrat(color: textPrimary, fontSize: 17, fontWeight: FontWeight.w700),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: border, width: 1),
      ),
      color: surfaceCard,
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primary, foregroundColor: Colors.white, elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        textStyle: GoogleFonts.montserrat(fontWeight: FontWeight.w700, fontSize: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true, fillColor: surface,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: border)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: border)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: primary, width: 2)),
      labelStyle: GoogleFonts.montserrat(fontSize: 13, color: textSecondary),
      hintStyle: GoogleFonts.montserrat(fontSize: 13, color: Color(0xFF3A6080)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),
  );
}