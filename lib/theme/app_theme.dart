import 'package:flutter/material.dart';

class AppTheme {
  static ThemeData get light => ThemeData(
        colorSchemeSeed: Colors.teal, // ganti warna sesuai selera
        useMaterial3: true,
        appBarTheme: const AppBarTheme(centerTitle: true),
      );
}
