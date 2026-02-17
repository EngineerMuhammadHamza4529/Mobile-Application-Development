import 'package:flutter/material.dart';

class TTextInputField {
  TTextInputField._();

  // Light Theme
  static InputDecorationTheme lightTextFieldTheme = InputDecorationTheme(
    border: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.grey, width: 2),
      borderRadius: BorderRadius.circular(12),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.grey, width: 1.5),
      borderRadius: BorderRadius.circular(12),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.black, width: 2),
      borderRadius: BorderRadius.circular(12),
    ),
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    prefixIconColor: Colors.grey,
    suffixIconColor: Colors.grey,
    hintStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      color: Colors.grey,
    ),
    counterStyle: const TextStyle(
      color: Colors.black,
      fontSize: 16,
      fontWeight: FontWeight.w800,
    ),
  );

  // Dark Theme
  static InputDecorationTheme darkTextFieldTheme = InputDecorationTheme(
    border: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.white54, width: 1.5),
      borderRadius: BorderRadius.circular(12),
    ),
    enabledBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.white38, width: 1.2),
      borderRadius: BorderRadius.circular(12),
    ),
    focusedBorder: OutlineInputBorder(
      borderSide: const BorderSide(color: Colors.white, width: 2),
      borderRadius: BorderRadius.circular(12),
    ),
    filled: true,
    fillColor: Colors.white.withOpacity(0.05),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
    prefixIconColor: Colors.white70,
    suffixIconColor: Colors.white70,
    hintStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w800,
      color: Colors.white70,
    ),
    counterStyle: const TextStyle(
      color: Colors.white,
      fontSize: 16,
      fontWeight: FontWeight.w800,
    ),
  );
}
