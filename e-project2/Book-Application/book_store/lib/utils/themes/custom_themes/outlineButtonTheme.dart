import 'package:flutter/material.dart';

class TOutlineButtonTheme {
  TOutlineButtonTheme._();

  // 🌤️ LIGHT THEME
  static OutlinedButtonThemeData lightOutlinButtonTheme =
      OutlinedButtonThemeData(
    style: ButtonStyle(
      elevation: const MaterialStatePropertyAll(0),
      backgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.pressed)) {
          return Colors.black.withOpacity(0.05); // Press shade
        }
        return Colors.transparent;
      }),
      foregroundColor: const MaterialStatePropertyAll(Colors.black),
      side: const MaterialStatePropertyAll(
        BorderSide(color: Colors.black, width: 1.2),
      ),
      textStyle: const MaterialStatePropertyAll(
        TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      shape: MaterialStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      padding: const MaterialStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      overlayColor: MaterialStatePropertyAll(
        Colors.black.withOpacity(0.08),
      ),
      animationDuration: const Duration(milliseconds: 180),
    ),
  );

  // 🌙 DARK THEME
  static OutlinedButtonThemeData darkOutlinButtonTheme =
      OutlinedButtonThemeData(
    style: ButtonStyle(
      elevation: const MaterialStatePropertyAll(0),
      backgroundColor: MaterialStateProperty.resolveWith((states) {
        if (states.contains(MaterialState.pressed)) {
          return Colors.white.withOpacity(0.08); // Press effect
        }
        return Colors.transparent;
      }),
      foregroundColor: const MaterialStatePropertyAll(Colors.white),
      side: const MaterialStatePropertyAll(
        BorderSide(color: Colors.white, width: 1.2),
      ),
      textStyle: const MaterialStatePropertyAll(
        TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
      ),
      shape: MaterialStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      padding: const MaterialStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      ),
      overlayColor: MaterialStatePropertyAll(
        Colors.white24,
      ),
      animationDuration: const Duration(milliseconds: 180),
    ),
  );
}
