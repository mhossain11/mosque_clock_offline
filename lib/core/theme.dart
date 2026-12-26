import 'package:flutter/material.dart';

abstract class AppColors {
  static const background = Color(0xFF0B221E);
  static const panel = Color(0xFF12362F);
  static const text = Color(0xFFF5F1E6);
  static const gold = Color(0xFFD9B368);
  static const muted = Color(0xFFA8C5BA);
  static const divider = Color(0xFF214A40);
  static const frame = Color(0xFF8F7A4A);
  static const warning = Color(0xFFFF9A85);
  static const warningPanel = Color(0xFF2A1C17);
}

final appTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  colorSchemeSeed: AppColors.gold,
  scaffoldBackgroundColor: AppColors.background,
  fontFamily: 'HindSiliguri',
);
