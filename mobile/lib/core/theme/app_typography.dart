import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  static TextTheme get textTheme {
    final base = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);
    return base.copyWith(
      displayLarge:
          GoogleFonts.bebasNeue(fontSize: 56, letterSpacing: 1, color: Colors.white),
      headlineLarge:
          GoogleFonts.bebasNeue(fontSize: 40, letterSpacing: 1, color: Colors.white),
      headlineMedium:
          GoogleFonts.bebasNeue(fontSize: 32, letterSpacing: 1, color: Colors.white),
      titleLarge:
          GoogleFonts.bebasNeue(fontSize: 24, letterSpacing: 0.5, color: Colors.white),
    );
  }
}