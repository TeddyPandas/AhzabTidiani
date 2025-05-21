import 'package:flutter/material.dart';

final appTheme = ThemeData(
  primarySwatch: const MaterialColor(0xFF4CAF50, {
    50: Color(0xFFE8F5E9),
    100: Color(0xFFC8E6C9),
    200: Color(0xFFA5D6A7),
    300: Color(0xFF81C784),
    400: Color(0xFF66BB6A),
    500: Color(0xFF4CAF50),
    600: Color(0xFF43A047),
    700: Color(0xFF388E3C),
    800: Color(0xFF2E7D32),
    900: Color(0xFF1B5E20),
  }),
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF4CAF50),
    secondary: const Color(0xFF9C27B0),
  ),
  useMaterial3: true,
  scaffoldBackgroundColor: Colors.grey.shade50,
  // textTheme: TextTheme(
  //   headline1: TextStyle(color: Colors.blue),
  //   headline2: TextStyle(color: Colors.green),
  //   headline3: TextStyle(color: Colors.orange),
  //   headline4: TextStyle(color: Colors.red),
  //   headline5: TextStyle(color: Colors.purple),
  //   headline6: TextStyle(color: Colors.teal),
  //   bodyText1: TextStyle(color: Colors.black87),
  //   bodyText2: TextStyle(color: Colors.black87),
  // ),
);

