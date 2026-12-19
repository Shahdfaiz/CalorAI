import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static const Color primaryGreen = Color(0xFF285B38);
  static const Color secondaryGreen = Color(0xFF79B96B);
  static const Color lightBackground = Color(0xFFFAFBF6);
  static const Color softGreen = Color(0xfff2f5f0);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color darkBackground = Color(0xFF142019);
  static const Color darkSurface = Color(0xFF203127);
  static const Color glassCard = Color.fromRGBO(255, 255, 255, 0.88);
  static const Color cardBorder = Color(0xFFE1EAD9);
  static const Color darkBrown = Color(0xFF294C35);
  static final ThemeData lightTheme = ThemeData(
    fontFamily: GoogleFonts.nunito().fontFamily,
    brightness: Brightness.light,
    scaffoldBackgroundColor: lightBackground,
    cardColor: lightSurface,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppTheme.primaryGreen,
      brightness: Brightness.light,
    ),
  );
  static final ThemeData darkTheme = ThemeData(
    fontFamily: GoogleFonts.nunito().fontFamily,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: darkBackground,
    cardColor: darkSurface,
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppTheme.primaryGreen,
      brightness: Brightness.dark,
    ),
  );
}
