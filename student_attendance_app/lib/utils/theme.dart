import 'package:flutter/material.dart';
import 'colors.dart';

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.light(
      primary:    AppColors.deepSea,
      secondary:  AppColors.pinkLady,
      surface:    AppColors.blushWhite,
      onPrimary:  AppColors.pinkLady,
      onSecondary: AppColors.deepSea,
    ),
    scaffoldBackgroundColor: AppColors.blushWhite,

    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.deepSea,
      foregroundColor: AppColors.pinkLady,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: AppColors.pinkLady,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.deepSea,
        foregroundColor: AppColors.pinkLady,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.dustyRose),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.dustyRose),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.deepSea, width: 2),
      ),
      labelStyle: const TextStyle(color: AppColors.slateBlue),
    ),

    cardTheme: CardThemeData(
      color: AppColors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.dustyRose),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
  );
}