// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

ThemeData buildAppTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: Colors.blueAccent),
    useMaterial3: true,
  );

  return base.copyWith(
    inputDecorationTheme: base.inputDecorationTheme.copyWith(
      border: const OutlineInputBorder(),
      filled: true,
      fillColor: base.colorScheme.surfaceContainerHighest.withOpacity(0.2),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size.fromHeight(48),
        textStyle: const TextStyle(fontWeight: FontWeight.w600),
      ),
    ),
    cardTheme: base.cardTheme.copyWith(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 1,
      margin: EdgeInsets.zero,
    ),
  );
}
