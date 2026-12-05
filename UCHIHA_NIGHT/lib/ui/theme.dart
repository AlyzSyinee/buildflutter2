import 'package:flutter/material.dart';

class NightColors {
  static const Color bg = Color(0xFF07080B);
  static const Color surface = Color(0xFF0E1016);
  static const Color surfaceHigh = Color(0xFF151824);
  static const Color red = Color(0xFFE5243B);
  static const Color redDeep = Color(0xFF8E1021);
  static const Color redSoft = Color(0xFFFF5A6B);
  static const Color text = Color(0xFFF4F5F7);
  static const Color textDim = Color(0xFF9AA0AE);
  static const Color textFaint = Color(0xFF5C6270);
  static const Color border = Color(0x14FFFFFF);
  static const Color success = Color(0xFF3DDC97);
  static const Color warning = Color(0xFFF5B342);

  static const LinearGradient redGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF3B52), Color(0xFFB3122A)],
  );
}

ThemeData buildNightTheme() {
  final ThemeData base = ThemeData(brightness: Brightness.dark, useMaterial3: true);
  final OutlineInputBorder normal = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: const BorderSide(color: NightColors.border),
  );
  return base.copyWith(
    scaffoldBackgroundColor: NightColors.bg,
    colorScheme: const ColorScheme.dark(
      primary: NightColors.red,
      secondary: NightColors.redSoft,
      surface: NightColors.surface,
    ),
    textTheme: base.textTheme.apply(
      bodyColor: NightColors.text,
      displayColor: NightColors.text,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: NightColors.text),
      titleTextStyle: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: NightColors.text,
        letterSpacing: .3,
      ),
    ),
    textSelectionTheme: const TextSelectionThemeData(cursorColor: NightColors.red),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: NightColors.surfaceHigh,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 17),
      hintStyle: const TextStyle(color: NightColors.textFaint),
      labelStyle: const TextStyle(color: NightColors.textDim),
      prefixIconColor: NightColors.textDim,
      suffixIconColor: NightColors.textDim,
      border: normal,
      enabledBorder: normal,
      disabledBorder: normal,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: NightColors.red, width: 1.4),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: NightColors.surfaceHigh,
      contentTextStyle: const TextStyle(color: NightColors.text),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}
