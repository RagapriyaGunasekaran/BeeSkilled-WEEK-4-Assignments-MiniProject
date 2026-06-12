import 'package:flutter/material.dart';

class AppColors {
  // Primary palette
  static const Color mochaBerry = Color(0xFF7B4955);
  static const Color softVanilla = Color(0xFFF4EDDB);

  // Derived shades
  static const Color darkBerry = Color(0xFF3D2028);
  static const Color lightBerry = Color(0xFFAD7A85);
  static const Color creamWhite = Color(0xFFFFF8EF);
  static const Color warmGrey = Color(0xFF8A7A7D);

  // Functional colors
  static const Color success = Color(0xFF4CAF50);
  static const Color error = Color(0xFFE53935);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF1E88E5);
}

class AppTheme {
  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: ColorScheme.light(
      primary: AppColors.mochaBerry,
      onPrimary: Colors.white,
      secondary: AppColors.lightBerry,
      onSecondary: Colors.white,
      surface: AppColors.softVanilla,
      onSurface: AppColors.darkBerry,
      background: AppColors.creamWhite,
      onBackground: AppColors.darkBerry,
      error: AppColors.error,
    ),
    scaffoldBackgroundColor: AppColors.creamWhite,
    navigationBarTheme: NavigationBarThemeData(
  backgroundColor: Colors.transparent,
),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.mochaBerry,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.5,
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.mochaBerry,
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.mochaBerry,
        side: const BorderSide(color: AppColors.mochaBerry, width: 1.5),
        minimumSize: const Size(double.infinity, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.softVanilla,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.lightBerry),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: AppColors.mochaBerry.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.mochaBerry, width: 2),
      ),
      labelStyle: const TextStyle(color: AppColors.warmGrey),
      prefixIconColor: AppColors.mochaBerry,
    ),
    // Line ~84 and ~182 — change both
cardTheme: CardThemeData(    // ← was CardTheme(
  color: AppColors.softVanilla,
  elevation: 2,
  shadowColor: AppColors.mochaBerry.withOpacity(0.15),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: AppColors.softVanilla,
      selectedItemColor: AppColors.mochaBerry,
      unselectedItemColor: AppColors.warmGrey,
      type: BottomNavigationBarType.fixed,
      elevation: 8,
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.mochaBerry,
      foregroundColor: Colors.white,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.softVanilla,
      selectedColor: AppColors.mochaBerry,
      labelStyle: const TextStyle(color: AppColors.darkBerry),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.lightBerry),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: AppColors.mochaBerry.withOpacity(0.15),
      thickness: 1,
    ),
    textTheme: const TextTheme(
      displayLarge: TextStyle(
          color: AppColors.darkBerry,
          fontSize: 32,
          fontWeight: FontWeight.bold),
      headlineLarge: TextStyle(
          color: AppColors.darkBerry,
          fontSize: 24,
          fontWeight: FontWeight.w700),
      headlineMedium: TextStyle(
          color: AppColors.darkBerry,
          fontSize: 20,
          fontWeight: FontWeight.w600),
      titleLarge: TextStyle(
          color: AppColors.darkBerry,
          fontSize: 18,
          fontWeight: FontWeight.w600),
      titleMedium: TextStyle(
          color: AppColors.darkBerry,
          fontSize: 16,
          fontWeight: FontWeight.w500),
      bodyLarge:
          TextStyle(color: AppColors.darkBerry, fontSize: 16, height: 1.5),
      bodyMedium:
          TextStyle(color: AppColors.warmGrey, fontSize: 14, height: 1.4),
      labelLarge: TextStyle(
          color: AppColors.mochaBerry,
          fontSize: 14,
          fontWeight: FontWeight.w600),
    ),
  );

  static ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorScheme: ColorScheme.dark(
    primary: AppColors.lightBerry,
    onPrimary: AppColors.darkBerry,
    secondary: AppColors.mochaBerry,
    onSecondary: Colors.white,
    surface: const Color(0xFF2A1A1E),
    onSurface: AppColors.softVanilla,
    background: const Color(0xFF1A0E10),
    onBackground: AppColors.softVanilla,
    error: AppColors.error,
  ),
  scaffoldBackgroundColor: const Color(0xFF1A0E10),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF2A1A1E),
    foregroundColor: AppColors.softVanilla,
    elevation: 0,
    centerTitle: true,
    titleTextStyle: TextStyle(
      color: AppColors.softVanilla,
      fontSize: 20,
      fontWeight: FontWeight.w600,
    ),
  ),
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.lightBerry,
      foregroundColor: AppColors.darkBerry,
      minimumSize: const Size(double.infinity, 52),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    ),
  ),
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: const Color(0xFF2A1A1E),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.lightBerry),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: AppColors.lightBerry.withOpacity(0.3)),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.lightBerry, width: 2),
    ),
    labelStyle: const TextStyle(color: AppColors.softVanilla),
    hintStyle: TextStyle(color: AppColors.softVanilla.withOpacity(0.4)),
    prefixIconColor: AppColors.lightBerry,
  ),
  cardTheme: CardThemeData(
    color: const Color(0xFF2A1A1E),
    elevation: 4,
    shadowColor: Colors.black38,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  ),
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: Color(0xFF2A1A1E),
    selectedItemColor: AppColors.lightBerry,
    unselectedItemColor: AppColors.warmGrey,
    type: BottomNavigationBarType.fixed,
  ),
  chipTheme: ChipThemeData(
    backgroundColor: const Color(0xFF2A1A1E),
    selectedColor: AppColors.lightBerry,
    labelStyle: const TextStyle(color: AppColors.softVanilla),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(20),
      side: BorderSide(color: AppColors.lightBerry.withOpacity(0.4)),
    ),
  ),
  dividerTheme: DividerThemeData(
    color: AppColors.lightBerry.withOpacity(0.15),
    thickness: 1,
  ),
  textTheme: const TextTheme(
    displayLarge: TextStyle(
        color: AppColors.softVanilla,
        fontSize: 32,
        fontWeight: FontWeight.bold),
    headlineLarge: TextStyle(
        color: AppColors.softVanilla,
        fontSize: 24,
        fontWeight: FontWeight.w700),
    headlineMedium: TextStyle(
        color: AppColors.softVanilla,
        fontSize: 20,
        fontWeight: FontWeight.w600),
    titleLarge: TextStyle(
        color: AppColors.softVanilla,
        fontSize: 18,
        fontWeight: FontWeight.w600),
    titleMedium: TextStyle(
        color: AppColors.softVanilla,
        fontSize: 16,
        fontWeight: FontWeight.w500),
    bodyLarge: TextStyle(
        color: AppColors.softVanilla, fontSize: 16, height: 1.5),
    bodyMedium: TextStyle(
        color: AppColors.warmGrey, fontSize: 14, height: 1.4),
    labelLarge: TextStyle(
        color: AppColors.lightBerry,
        fontSize: 14,
        fontWeight: FontWeight.w600),
  ),
  floatingActionButtonTheme: const FloatingActionButtonThemeData(
    backgroundColor: AppColors.lightBerry,
    foregroundColor: AppColors.darkBerry,
  ),
  drawerTheme: const DrawerThemeData(
    backgroundColor: Color(0xFF1A0E10),
  ),
);
}