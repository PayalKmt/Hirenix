import 'package:flutter/material.dart';
import 'package:hirenix/utils/app_constants.dart';

class CustomTheme {
  static ThemeData lightTheme = ThemeData(
    scaffoldBackgroundColor: AppConstants.scaffoldBgColor,
    useMaterial3: true,
    fontFamily: 'Inter',
    appBarTheme: const AppBarTheme(
      backgroundColor: AppConstants.scaffoldBgColor,
      elevation: 0,
      centerTitle: false,
    ),
    cardTheme: CardThemeData(
      color: AppConstants.surfaceColor,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    ),
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      elevation: 0,
      backgroundColor: Colors.transparent,
    ),
  );
}
