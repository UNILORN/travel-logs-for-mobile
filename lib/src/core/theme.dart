import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  const baseColor = Color(0xFF005F73);
  const accentColor = Color(0xFFEE9B00);

  return ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: baseColor,
      primary: baseColor,
      secondary: accentColor,
      surface: const Color(0xFFF8F4EC),
    ),
    scaffoldBackgroundColor: const Color(0xFFFFFBF5),
    useMaterial3: true,
    appBarTheme: const AppBarTheme(centerTitle: false),
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
      alignLabelWithHint: true,
    ),
  );
}
