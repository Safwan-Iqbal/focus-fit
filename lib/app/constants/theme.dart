// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

class AppTheme {

  // Light Colors
  static const lightTextColor = Color(0xFF04110F);
  static const lightBackgroundColor = Color(0xFFF7FDFD);
  static const lightPrimaryColor = Color(0xFF4ACDCF);
  static const lightPrimaryFgColor = Color(0xFF04110F);
  static const lightSecondaryColor = Color(0xFF92AEE2);
  static const lightSecondaryFgColor = Color(0xFF04110F);
  static const lightAccentColor = Color(0xFF6A6FD7);
  static const lightAccentFgColor = Color(0xFF04110F);

  // Dark Colors
  static const darkTextColor = Color(0xFFEEFBF9);
  static const darkBackgroundColor = Color(0xFF020808);
  static const darkPrimaryColor = Color(0xFF30B3B5);
  static const darkPrimaryFgColor = Color(0xFF020808);
  static const darkSecondaryColor = Color(0xFF1D396D);
  static const darkSecondaryFgColor = Color(0xFFEEFBF9);
  static const darkAccentColor = Color(0xFF282D95);
  static const darkAccentFgColor = Color(0xFFEEFBF9);

  // Light Color Scheme
  static const lightColorScheme = ColorScheme(
    brightness: Brightness.light,
    background: lightBackgroundColor,
    onBackground: lightTextColor,
    surface: lightBackgroundColor,
    onSurface: lightTextColor,
    primary: lightPrimaryColor,
    onPrimary: lightPrimaryFgColor,
    secondary: lightSecondaryColor,
    onSecondary: lightSecondaryFgColor,
    tertiary: lightAccentColor,
    onTertiary: lightAccentFgColor,
    error: Color(0xFFB3261E),
    onError: Colors.white,
  );

  // ===========================
  // Dark Color Scheme
  // ===========================

  static const darkColorScheme = ColorScheme(
    brightness: Brightness.dark,
    background: darkBackgroundColor,
    onBackground: darkTextColor,
    surface: darkBackgroundColor,
    onSurface: darkTextColor,
    primary: darkPrimaryColor,
    onPrimary: darkPrimaryFgColor,
    secondary: darkSecondaryColor,
    onSecondary: darkSecondaryFgColor,
    tertiary: darkAccentColor,
    onTertiary: darkAccentFgColor,
    error: Color(0xFFF2B8B5),
    onError: Color(0xFF601410),
  );

  // Light Theme
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        colorScheme: lightColorScheme,
        scaffoldBackgroundColor: lightBackgroundColor,

        appBarTheme: const AppBarTheme(
          backgroundColor: lightBackgroundColor,
          foregroundColor: lightTextColor,
          elevation: 0,
          centerTitle: true,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: lightPrimaryColor,
            foregroundColor: lightPrimaryFgColor,
            elevation: 0,
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: lightPrimaryColor,
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: lightPrimaryColor,
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: lightSecondaryColor.withOpacity(0.5)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(
              color: lightPrimaryColor,
              width: 2,
            ),
          ),
        ),

        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );

  // Dark Theme
  static ThemeData get dark => ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: darkColorScheme,
        scaffoldBackgroundColor: darkBackgroundColor,

        appBarTheme: const AppBarTheme(
          backgroundColor: darkBackgroundColor,
          foregroundColor: darkTextColor,
          elevation: 0,
          centerTitle: true,
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: darkPrimaryColor,
            foregroundColor: darkPrimaryFgColor,
            elevation: 0,
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: darkPrimaryColor,
          ),
        ),

        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: darkPrimaryColor,
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF0D1515),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                BorderSide(color: darkSecondaryColor.withOpacity(0.6)),
          ),
          focusedBorder: const OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
            borderSide: BorderSide(
              color: darkPrimaryColor,
              width: 2,
            ),
          ),
        ),

        cardTheme: CardThemeData(
          color: const Color(0xFF0A1212),
          elevation: 1,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
}