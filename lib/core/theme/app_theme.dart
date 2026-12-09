import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

const Color primaryDark = Color(0xFF4B2E1F); // cokelat tua
const Color primaryMedium = Color(0xFF8D5B43);
const Color cream = Color(0xFFF5EFE6);
const Color beige = Color(0xFFE8DCC8);
const Color white = Colors.white;
const Color black = Color(0xFF1A1A1A);

ThemeData appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  scaffoldBackgroundColor: cream,
  colorScheme: const ColorScheme.light(
    primary: primaryDark,
    secondary: primaryMedium,
    background: cream,
    surface: white,
    onPrimary: white,
    onSecondary: white,
    onBackground: black,
    onSurface: black,
  ),
  textTheme: GoogleFonts.poppinsTextTheme(),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: primaryDark,
      foregroundColor: white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 14),
      textStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
    ),
  ),
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: primaryDark,
      side: const BorderSide(color: primaryDark),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(vertical: 14),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  ),
  cardTheme: CardThemeData(
    color: white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
  ),
);
