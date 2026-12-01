import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTypography {
  static TextTheme get textTheme {
    final base = GoogleFonts.interTextTheme(ThemeData.dark().textTheme);
    return base
        .copyWith(
          displayLarge: GoogleFonts.bebasNeue(fontSize: 56, letterSpacing: 1),
          headlineLarge: GoogleFonts.bebasNeue(fontSize: 40, letterSpacing: 1),
          headlineMedium: GoogleFonts.bebasNeue(fontSize: 32, letterSpacing: 1),
          titleLarge: GoogleFonts.bebasNeue(fontSize: 24, letterSpacing: 0.5),
        )
        .apply(bodyColor: Colors.white, displayColor: Colors.white);
  }
}