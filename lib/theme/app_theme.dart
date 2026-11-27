import 'package:flutter/material.dart';
import '../constants/colors.dart';

class AppTheme {
  static final ThemeData light = ThemeData(
    useMaterial3: true,

    // WARNA UTAMA APLIKASI
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
    ),

    // WARNA LATAR BELAKANG
    scaffoldBackgroundColor: AppColors.accentColor,

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondaryColor
      )
    )
  );
}