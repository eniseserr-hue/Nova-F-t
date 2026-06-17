import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppColors {
  static const ink = Color(0xFF07111F);
  static const ink2 = Color(0xFF0D1A2C);
  static const panel = Color(0xFF101C2F);
  static const panel2 = Color(0xFF0A1022);
  static const line = Color(0xFF243249);
  static const text = Color(0xFFF6F8FF);
  static const muted = Color(0xFF8D96A8);
  static const cyan = Color(0xFF46F5E3);
  static const green = Color(0xFF45E783);
  static const blue = Color(0xFF61B5FF);
  static const orange = Color(0xFFFF8A2A);
  static const purple = Color(0xFFC276FF);
  static const danger = Color(0xFFFF6B6B);
}

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.ink,
      fontFamily: 'Roboto',
      colorScheme: const ColorScheme.dark(
        primary: AppColors.cyan,
        secondary: AppColors.green,
        surface: AppColors.panel,
        error: AppColors.danger,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontSize: 34, height: 1.05, fontWeight: FontWeight.w900, color: AppColors.text),
        headlineMedium: TextStyle(fontSize: 26, height: 1.1, fontWeight: FontWeight.w900, color: AppColors.text),
        titleLarge: TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: AppColors.text),
        titleMedium: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.text),
        bodyLarge: TextStyle(fontSize: 16, height: 1.45, color: AppColors.text),
        bodyMedium: TextStyle(fontSize: 14, height: 1.35, color: AppColors.muted),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, letterSpacing: .5),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.ink2,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle(
          statusBarColor: AppColors.ink2,
          statusBarIconBrightness: Brightness.light,
          systemNavigationBarColor: Color(0xFF202020),
          systemNavigationBarIconBrightness: Brightness.light,
        ),
      ),
    );
  }
}
